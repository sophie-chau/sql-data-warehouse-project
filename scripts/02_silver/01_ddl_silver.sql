/*
===============================================================================
Script   : 01_ddl_silver.sql
Layer    : Silver
Purpose  : Create the silver tables for the CRM and ERP sources.
           Columns are strictly typed (DATE, DECIMAL, INT): silver holds
           cleaned, standardized and deduplicated data.
Depends  : 00_init/01_create_schemas.sql
Warning  : drops and recreates the tables, so loaded data is deleted.
===============================================================================
*/

-- ---------------------------------------------------------------------------
-- CRM source
-- ---------------------------------------------------------------------------

-- crm_cust_info: one row per customer (latest record kept)
DROP TABLE IF EXISTS bikeflow_silver.crm_cust_info;
CREATE TABLE bikeflow_silver.crm_cust_info (
  cst_id              VARCHAR(50)  NOT NULL,
  cst_key             VARCHAR(50),
  cst_firstname       VARCHAR(100),
  cst_lastname        VARCHAR(100),
  cst_marital_status  VARCHAR(20),
  cst_gndr            VARCHAR(20),
  cst_create_date     DATE,
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (cst_id)
);

-- crm_prd_info: product history (one row per product version)
DROP TABLE IF EXISTS bikeflow_silver.crm_prd_info;
CREATE TABLE bikeflow_silver.crm_prd_info (
  prd_id              INT,
  prd_cat             VARCHAR(50),
  prd_key             VARCHAR(50),
  prd_nm              VARCHAR(100),
  prd_cost            DECIMAL(10,2),
  prd_line            VARCHAR(50),
  prd_start_dt        DATE,
  prd_end_dt          DATE,
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- crm_sales_details: sales order lines
DROP TABLE IF EXISTS bikeflow_silver.crm_sales_details;
CREATE TABLE bikeflow_silver.crm_sales_details (
  sls_ord_num         VARCHAR(50),
  sls_prd_key         VARCHAR(50),
  sls_cust_id         VARCHAR(50),
  sls_order_dt        DATE,
  sls_ship_dt         DATE,
  sls_due_dt          DATE,
  sls_sales           DECIMAL(12,2),
  sls_quantity        INT,
  sls_price           DECIMAL(12,2),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------------
-- ERP source
-- ---------------------------------------------------------------------------

-- erp_cust_az12: customer demographics (birth date, gender)
DROP TABLE IF EXISTS bikeflow_silver.erp_cust_az12;
CREATE TABLE bikeflow_silver.erp_cust_az12 (
  cid                 VARCHAR(50),
  bdate               DATE,
  gen                 VARCHAR(20),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- erp_loc_a101: customer country
DROP TABLE IF EXISTS bikeflow_silver.erp_loc_a101;
CREATE TABLE bikeflow_silver.erp_loc_a101 (
  cid                 VARCHAR(50),
  cntry               VARCHAR(100),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- erp_px_cat_g1v2: product categories
DROP TABLE IF EXISTS bikeflow_silver.erp_px_cat_g1v2;
CREATE TABLE bikeflow_silver.erp_px_cat_g1v2 (
  id                  VARCHAR(50),
  cat                 VARCHAR(100),
  subcat              VARCHAR(100),
  maintenance         VARCHAR(20),
  _loaded_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
