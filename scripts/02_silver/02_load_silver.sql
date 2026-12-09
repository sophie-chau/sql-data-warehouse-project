/*
===============================================================================
Script   : 02_load_silver.sql
Layer    : Silver
Purpose  : Transform bronze data and load it into the silver tables:
           trim text, standardize codes, cast types, deduplicate, fix dates.
           Full reload: each table is truncated, then loaded.
Depends  : 01_ddl_silver.sql, and bronze tables loaded (02_load_bronze.sql)
Warning  : truncates each silver table before loading, so existing data is deleted.
===============================================================================
*/

-- ---------------------------------------------------------------------------
-- CRM source
-- ---------------------------------------------------------------------------

-- 1. crm_cust_info
-- Keep the latest record per customer; standardize marital status and gender.
TRUNCATE TABLE bikeflow_silver.crm_cust_info;
INSERT INTO bikeflow_silver.crm_cust_info
  (cst_id, cst_key, cst_firstname, cst_lastname,
   cst_marital_status, cst_gndr, cst_create_date)
SELECT
  TRIM(cst_id)        AS cst_id,
  TRIM(cst_key)       AS cst_key,
  TRIM(cst_firstname) AS cst_firstname,
  TRIM(cst_lastname)  AS cst_lastname,
  CASE UPPER(TRIM(cst_marital_status))
    WHEN 'M' THEN 'Married'
    WHEN 'S' THEN 'Single'
    ELSE 'n/a'
  END AS cst_marital_status,
  CASE UPPER(TRIM(cst_gndr))
    WHEN 'F' THEN 'Female'
    WHEN 'M' THEN 'Male'
    ELSE 'n/a'
  END AS cst_gndr,
  STR_TO_DATE(TRIM(cst_create_date), '%m/%d/%Y') AS cst_create_date
FROM (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY TRIM(cst_id)
           ORDER BY STR_TO_DATE(TRIM(cst_create_date), '%m/%d/%Y') DESC
         ) AS flag_last
  FROM bikeflow_bronze.crm_cust_info
  WHERE TRIM(cst_id) <> ''          -- also excludes NULL ids
) t
WHERE flag_last = 1;

-- 2. crm_prd_info
-- Split prd_key into category + key, decode product line,
-- and derive the end date from the next version's start date.
TRUNCATE TABLE bikeflow_silver.crm_prd_info;
INSERT INTO bikeflow_silver.crm_prd_info
  (prd_id, prd_cat, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt, prd_end_dt)
WITH temp AS (
  SELECT
    CAST(NULLIF(TRIM(prd_id), '') AS SIGNED)                      AS prd_id,
    REPLACE(LEFT(TRIM(prd_key), 5), '-', '_')                     AS prd_cat,
    SUBSTRING(TRIM(prd_key), 7)                                   AS prd_key,
    TRIM(prd_nm)                                                  AS prd_nm,
    COALESCE(CAST(NULLIF(TRIM(prd_cost), '') AS DECIMAL(10,2)), 0) AS prd_cost,
    CASE UPPER(TRIM(prd_line))
      WHEN 'R' THEN 'Road'
      WHEN 'S' THEN 'Other Sales'
      WHEN 'M' THEN 'Mountain'
      WHEN 'T' THEN 'Touring'
      ELSE 'n/a'
    END                                                           AS prd_line,
    STR_TO_DATE(TRIM(prd_start_dt), '%Y-%m-%d')                   AS prd_start_dt
  FROM bikeflow_bronze.crm_prd_info
)
SELECT
  prd_id, prd_cat, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt,
  DATE_SUB(
    LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt),
    INTERVAL 1 DAY
  ) AS prd_end_dt
FROM temp;

-- 3. crm_sales_details
-- Convert YYYYMMDD text to DATE (invalid -> NULL);
-- repair sales and price when missing, non-positive, or inconsistent
-- (sales = quantity * price).
TRUNCATE TABLE bikeflow_silver.crm_sales_details;
INSERT INTO bikeflow_silver.crm_sales_details
  (sls_ord_num, sls_prd_key, sls_cust_id, sls_order_dt, sls_ship_dt, sls_due_dt,
   sls_sales, sls_quantity, sls_price)
SELECT
  sls_ord_num,
  sls_prd_key,
  sls_cust_id,
  CASE WHEN order_dt REGEXP '^[0-9]{8}$' AND order_dt <> '00000000'
       THEN STR_TO_DATE(order_dt, '%Y%m%d') END AS sls_order_dt,
  CASE WHEN ship_dt  REGEXP '^[0-9]{8}$' AND ship_dt  <> '00000000'
       THEN STR_TO_DATE(ship_dt,  '%Y%m%d') END AS sls_ship_dt,
  CASE WHEN due_dt   REGEXP '^[0-9]{8}$' AND due_dt   <> '00000000'
       THEN STR_TO_DATE(due_dt,   '%Y%m%d') END AS sls_due_dt,
  CASE WHEN sales IS NULL OR sales <= 0 OR sales <> qty * ABS(price)
       THEN qty * ABS(price)
       ELSE sales
  END AS sls_sales,
  qty AS sls_quantity,
  CASE WHEN price IS NULL OR price <= 0
       THEN sales / NULLIF(qty, 0)
       ELSE price
  END AS sls_price
FROM (
  SELECT
    TRIM(sls_ord_num)                                   AS sls_ord_num,
    TRIM(sls_prd_key)                                   AS sls_prd_key,
    TRIM(sls_cust_id)                                   AS sls_cust_id,
    TRIM(sls_order_dt)                                  AS order_dt,
    TRIM(sls_ship_dt)                                   AS ship_dt,
    TRIM(sls_due_dt)                                    AS due_dt,
    CAST(NULLIF(TRIM(sls_sales), '')    AS DECIMAL(12,2)) AS sales,
    CAST(NULLIF(TRIM(sls_quantity), '') AS SIGNED)        AS qty,
    CAST(NULLIF(TRIM(sls_price), '')    AS DECIMAL(12,2)) AS price
  FROM bikeflow_bronze.crm_sales_details
) s;

-- ---------------------------------------------------------------------------
-- ERP source
-- ---------------------------------------------------------------------------

-- 4. erp_cust_az12
-- Remove the 'NAS' prefix from ids, null out impossible birth dates,
-- standardize gender.
TRUNCATE TABLE bikeflow_silver.erp_cust_az12;
INSERT INTO bikeflow_silver.erp_cust_az12 (cid, bdate, gen)
SELECT
  CASE WHEN TRIM(cid) LIKE 'NAS%' THEN SUBSTRING(TRIM(cid), 4)
       ELSE TRIM(cid)
  END AS cid,
  CASE WHEN bdate_d BETWEEN '1926-01-01' AND CURRENT_DATE() THEN bdate_d
       ELSE NULL
  END AS bdate,
  CASE WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')   THEN 'Male'
       WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
       ELSE NULL
  END AS gen
FROM (
  SELECT cid, gen, STR_TO_DATE(TRIM(bdate), '%Y-%m-%d') AS bdate_d
  FROM bikeflow_bronze.erp_cust_az12
) b;

-- 5. erp_loc_a101
-- Remove '-' from ids so they match crm_cust_info.cst_key; standardize country.
TRUNCATE TABLE bikeflow_silver.erp_loc_a101;
INSERT INTO bikeflow_silver.erp_loc_a101 (cid, cntry)
SELECT
  REPLACE(TRIM(cid), '-', '') AS cid,
  CASE WHEN TRIM(cntry) IN ('US', 'USA')         THEN 'United States'
       WHEN TRIM(cntry) = 'DE'                   THEN 'Germany'
       WHEN cntry IS NULL OR TRIM(cntry) = ''    THEN 'n/a'
       ELSE TRIM(cntry)
  END AS cntry
FROM bikeflow_bronze.erp_loc_a101;

-- 6. erp_px_cat_g1v2
-- Source data fix: id 'CO_PD' should be 'CO_PE' to match crm_prd_info.prd_cat.
TRUNCATE TABLE bikeflow_silver.erp_px_cat_g1v2;
INSERT INTO bikeflow_silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance)
SELECT
  CASE WHEN TRIM(id) = 'CO_PD' THEN 'CO_PE' ELSE TRIM(id) END AS id,
  TRIM(cat),
  TRIM(subcat),
  TRIM(maintenance)
FROM bikeflow_bronze.erp_px_cat_g1v2;
