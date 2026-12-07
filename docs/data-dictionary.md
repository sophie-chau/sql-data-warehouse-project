# Data Dictionary: Sales Data Warehouse (Gold Layer)

The Gold layer is the business-level representation of the data, structured to support analytical and reporting use cases. It consists of dimension tables and a fact table for sales.

## Tables
- [gold.dim_customers](#golddim_customers): customer details
- [gold.dim_products](#golddim_products): product details
- [gold.fact_sales](#goldfact_sales): sales order lines

## gold.dim_customers

**Purpose:** Stores customer details enriched with demographic and geographic data. One row for customer.

**Type:** Dimension table

| Column Name | Data Type | Description |
|---|---|---|
| **customer_key** | INT | Surrogate key uniquely identifying each customer record in the dimension table (**primary key**). |
| customer_id | INT | Unique numerical identifier assigned to each customer. |
| customer_number | NVARCHAR(50) | Alphanumeric identifier representing the customer, used for tracking and referencing. |
| first_name | NVARCHAR(50) | The customer's first name, as recorded in the system. |
| last_name | NVARCHAR(50) | The customer's last name or family name. |
| country | NVARCHAR(50) | The country of residence for the customer (e.g., 'Australia'). |
| marital_status | NVARCHAR(50) | The marital status of the customer (e.g., 'Married', 'Single'). |
| gender | NVARCHAR(50) | The gender of the customer (e.g., 'Male', 'Female', 'n/a'). |
| birthdate | DATE | The date of birth of the customer, formatted as YYYY-MM-DD (e.g., 1971-10-06). |
| create_date | DATE | The date the customer record was created in the system. |

## gold.dim_products

**Purpose:** Provides information about the products and their attributes. One row per product.

**Type:** Dimension table

| Column Name | Data Type | Description |
|---|---|---|
| **product_key** | INT | Surrogate key uniquely identifying each product record in the product dimension table (**primary key**). |
| product_id | INT | A unique identifier assigned to the product for internal tracking and referencing. |
| product_number | NVARCHAR(50) | A structured alphanumeric code representing the product, often used for categorization or inventory. |
| product_name | NVARCHAR(50) | Descriptive name of the product, including key details such as type, color, and size. |
| category_id | NVARCHAR(50) | A unique identifier for the product's category, linking to its high-level classification. |
| category | NVARCHAR(50) | The broader classification of the product (e.g., Bikes, Components) to group related items. |
| subcategory | NVARCHAR(50) | A more detailed classification of the product within the category, such as product type. |
| maintenance | NVARCHAR(50) | Indicates whether the product requires maintenance (e.g., 'Yes', 'No'). |
| cost | INT | The cost or base price of the product, measured in whole monetary units. |
| product_line | NVARCHAR(50) | The specific product line or series to which the product belongs (e.g., Road, Mountain). |
| start_date | DATE | The date when the product became available for sale or use, formatted as YYYY-MM-DD. |

## gold.fact_sales

**Purpose:** Stores transactional sales data for analytical purposes. One row per order line.

**Type:** Fact table

| Column Name | Data Type | Description |
|---|---|---|
| order_number | NVARCHAR(50) | A unique alphanumeric identifier for each sales order (e.g., 'SO54496'). An order can contain several lines. |
| product_key | INT | Surrogate key linking the order line to the product dimension table (foreign key to gold.dim_products). |
| customer_key | INT | Surrogate key linking the order line to the customer dimension table (foreign key to gold.dim_customers). |
| order_date | DATE | The date when the order was placed. |
| shipping_date | DATE | The date when the order was shipped to the customer. |
| due_date | DATE | The date when the order payment was due. |
| sales_amount | INT | The total monetary value of the sale for the line item, in whole currency units (e.g., 25). |
| quantity | INT | The number of units of the product ordered for the line item (e.g., 1). |
| price | INT | The price per unit of the product for the line item, in whole currency units (e.g., 25). |

## Relationships

- gold.fact_sales.customer_key → gold.dim_customers.customer_key (many sales lines to one customer)
- gold.fact_sales.product_key → gold.dim_products.product_key (many sales lines to one product)

## Notes

- Personal data (PII): first_name, last_name, gender, birthdate in gold.dim_customers. Restrict access accordingly.
- Special values: 'n/a' means the value is unknown or not provided by the source systems.
- Gold objects are views built on the Silver layer, so they always reflect the latest load.
