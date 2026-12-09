/* =============================================================================
   Gold Layer – BikeFlow
   -----------------------------------------------------------------------------
   Purpose : Build the business-ready star schema on top of the silver layer.
   Source  : bikeflow_silver.*
   Target  : bikeflow_gold.*
   Objects : dim_customers, dim_products, fact_sales
   Order   : Dimensions first, then the fact view (fact_sales depends on both).
   ============================================================================= */


/* -----------------------------------------------------------------------------
   1. dim_customers
   Grain   : one row per customer
   Sources : crm_cust_info (master), erp_cust_az12 (birthday, gender fallback),
             erp_loc_a101 (country)
   ----------------------------------------------------------------------------- */
DROP VIEW IF EXISTS bikeflow_gold.dim_customers;

CREATE VIEW bikeflow_gold.dim_customers AS
SELECT
    ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS customer_key,   -- surrogate key
    ci.cst_id             AS customer_id,
    ci.cst_key            AS customer_number,
    ci.cst_firstname      AS first_name,
    ci.cst_lastname       AS last_name,
    la.cntry              AS country,
    ci.cst_marital_status AS marital_status,
    CASE
        WHEN ci.cst_gndr <> 'n/a' THEN ci.cst_gndr            -- CRM is the master for gender
        ELSE COALESCE(ei.gen, 'n/a')                          -- fall back to ERP
    END                   AS gender,
    ei.bdate              AS birthday,
    ci.cst_create_date    AS create_date
FROM bikeflow_silver.crm_cust_info AS ci
LEFT JOIN bikeflow_silver.erp_cust_az12 AS ei
       ON ci.cst_key = ei.cid
LEFT JOIN bikeflow_silver.erp_loc_a101 AS la
       ON ci.cst_key = la.cid;


/* -----------------------------------------------------------------------------
   2. dim_products
   Grain   : one row per active product
   Sources : crm_prd_info, erp_px_cat_g1v2 (category hierarchy)
   ----------------------------------------------------------------------------- */
DROP VIEW IF EXISTS bikeflow_gold.dim_products;

CREATE VIEW bikeflow_gold.dim_products AS
SELECT
    ROW_NUMBER() OVER (ORDER BY p.prd_start_dt, p.prd_key) AS product_key,  -- surrogate key
    p.prd_id        AS product_id,
    p.prd_key       AS product_number,
    p.prd_nm        AS product_name,
    c.id            AS category_id,
    c.cat           AS category_name,
    c.subcat        AS subcategory,
    c.maintenance   AS maintenance,
    p.prd_cost      AS cost,
    p.prd_line      AS product_line,
    p.prd_start_dt  AS start_date
FROM bikeflow_silver.crm_prd_info AS p
LEFT JOIN bikeflow_silver.erp_px_cat_g1v2 AS c
       ON p.prd_cat = c.id
WHERE p.prd_end_dt IS NULL;                                   -- active products only


/* -----------------------------------------------------------------------------
   3. fact_sales
   Grain   : one row per order line
   Sources : crm_sales_details, joined to the gold dimensions for surrogate keys
   ----------------------------------------------------------------------------- */
DROP VIEW IF EXISTS bikeflow_gold.fact_sales;

CREATE VIEW bikeflow_gold.fact_sales AS
SELECT
    s.sls_ord_num   AS order_number,
    p.product_key,
    c.customer_key,
    s.sls_order_dt  AS order_date,
    s.sls_ship_dt   AS ship_date,
    s.sls_due_dt    AS due_date,
    s.sls_sales     AS sale_amount,
    s.sls_quantity  AS quantity,
    s.sls_price     AS price
FROM bikeflow_silver.crm_sales_details AS s
LEFT JOIN bikeflow_gold.dim_products AS p
       ON s.sls_prd_key = p.product_number
LEFT JOIN bikeflow_gold.dim_customers AS c
       ON s.sls_cust_id = c.customer_id;
