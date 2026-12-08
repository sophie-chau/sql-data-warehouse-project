/*
===============================================================================
Script   : 02_load_bronze.sql
Layer    : Bronze
Purpose  : Load raw CSV files from the CRM and ERP sources into bronze tables.
           Full reload: each table is truncated, then loaded as received.
Depends  : 01_ddl_bronze.sql
Requires : CSV files in the server's secure_file_priv folder
           (check: SHOW VARIABLES LIKE 'secure_file_priv';)
Warning  : truncates each bronze table before loading, so existing data is deleted.
===============================================================================
*/

-- Note: LINES TERMINATED BY '\r\n' assumes Windows line endings.
-- If a file uses '\n', change it, or the last column keeps a trailing \r.

-- ---------------------------------------------------------------------------
-- CRM source
-- ---------------------------------------------------------------------------

-- 1. crm_cust_info
TRUNCATE TABLE bikeflow_bronze.crm_cust_info;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cust_info.csv'
INTO TABLE bikeflow_bronze.crm_cust_info
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(cst_id, cst_key, cst_firstname, cst_lastname,
 cst_marital_status, cst_gndr, cst_create_date)
SET _source_file = 'cust_info.csv';

-- 2. crm_prd_info
TRUNCATE TABLE bikeflow_bronze.crm_prd_info;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/prd_info.csv'
INTO TABLE bikeflow_bronze.crm_prd_info
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(prd_id, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt, prd_end_dt)
SET _source_file = 'prd_info.csv';

-- 3. crm_sales_details
TRUNCATE TABLE bikeflow_bronze.crm_sales_details;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/sales_details.csv'
INTO TABLE bikeflow_bronze.crm_sales_details
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(sls_ord_num, sls_prd_key, sls_cust_id, sls_order_dt, sls_ship_dt, sls_due_dt,
 sls_sales, sls_quantity, sls_price)
SET _source_file = 'sales_details.csv';

-- ---------------------------------------------------------------------------
-- ERP source
-- ---------------------------------------------------------------------------

-- 4. erp_cust_az12
TRUNCATE TABLE bikeflow_bronze.erp_cust_az12;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CUST_AZ12.csv'
INTO TABLE bikeflow_bronze.erp_cust_az12
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(cid, bdate, gen)
SET _source_file = 'CUST_AZ12.csv';

-- 5. erp_loc_a101
TRUNCATE TABLE bikeflow_bronze.erp_loc_a101;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/LOC_A101.csv'
INTO TABLE bikeflow_bronze.erp_loc_a101
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(cid, cntry)
SET _source_file = 'LOC_A101.csv';

-- 6. erp_px_cat_g1v2
TRUNCATE TABLE bikeflow_bronze.erp_px_cat_g1v2;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/PX_CAT_G1V2.csv'
INTO TABLE bikeflow_bronze.erp_px_cat_g1v2
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(id, cat, subcat, maintenance)
SET _source_file = 'PX_CAT_G1V2.csv';
