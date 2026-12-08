/*
===============================================================================
Script   : 01_ddl_bronze.sql
Layer    : Bronze
Purpose  : Create the bronze tables for the CRM and ERP sources.
           Business columns are TEXT on purpose: bronze keeps raw data as
           received, and typing/validation happens in silver.
Depends  : 00_init/01_create_schemas.sql
Warning  : drops and recreates the tables, so loaded data is deleted.
===============================================================================
*/

-- ---------------------------------------------------------------------------
-- CRM source
-- ---------------------------------------------------------------------------

-- crm_cust_info: customer master data
DROP TABLE IF EXISTS bikeflow_bronze.crm_cust_info;
CREATE TABLE bikeflow_bronze.crm_cust_info (
  cst_id              TEXT,
  cst_key             TEXT,
  cst_firstname       TEXT,
  cst_lastname        TEXT,
  cst_marital_status  TEXT,
  cst_gndr            TEXT,
  cst_create_date     TEXT,
  _source_file        VARCHAR(255),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- crm_prd_info: product master data
DROP TABLE IF EXISTS bikeflow_bronze.crm_prd_info;
CREATE TABLE bikeflow_bronze.crm_prd_info (
  prd_id              TEXT,
  prd_key             TEXT,
  prd_nm              TEXT,
  prd_cost            TEXT,
  prd_line            TEXT,
  prd_start_dt        TEXT,
  prd_end_dt          TEXT,
  _source_file        VARCHAR(255),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- crm_sales_details: sales order lines
DROP TABLE IF EXISTS bikeflow_bronze.crm_sales_details;
CREATE TABLE bikeflow_bronze.crm_sales_details (
  sls_ord_num         TEXT,
  sls_prd_key         TEXT,
  sls_cust_id         TEXT,
  sls_order_dt        TEXT,
  sls_ship_dt         TEXT,
  sls_due_dt          TEXT,
  sls_sales           TEXT,
  sls_quantity        TEXT,
  sls_price           TEXT,
  _source_file        VARCHAR(255),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------------
-- ERP source
-- ---------------------------------------------------------------------------

-- erp_cust_az12: customer demographics (birth date, gender)
DROP TABLE IF EXISTS bikeflow_bronze.erp_cust_az12;
CREATE TABLE bikeflow_bronze.erp_cust_az12 (
  cid                 TEXT,
  bdate               TEXT,
  gen                 TEXT,
  _source_file        VARCHAR(255),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- erp_loc_a101: customer country
DROP TABLE IF EXISTS bikeflow_bronze.erp_loc_a101;
CREATE TABLE bikeflow_bronze.erp_loc_a101 (
  cid                 TEXT,
  cntry               TEXT,
  _source_file        VARCHAR(255),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- erp_px_cat_g1v2: product categories
DROP TABLE IF EXISTS bikeflow_bronze.erp_px_cat_g1v2;
CREATE TABLE bikeflow_bronze.erp_px_cat_g1v2 (
  id                  TEXT,
  cat                 TEXT,
  subcat              TEXT,
  maintenance         TEXT,
  _source_file        VARCHAR(255),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
