# E-Commerce-Data-Engineering-Project-with-Databricks

## 📋 Project Overview

This end-to-end data engineering learning project builds an e-commerce lakehouse on Databricks using the Medallion Architecture (Bronze, Silver and Gold). It follows the Codebasics tutorial's design for consolidating a conventional AWS-based data pipeline into a unified data and analytics platform.

The supplied synthetic CSV data is ingested, cleansed, transformed and modeled into analytics-ready Delta tables for sales reporting and exploration.

## 🎯 Business Problem

A traditional e-commerce data platform can have several challenges:

- **Fragmented ETL:** Processing logic spread across separate services such as AWS Lambda, Glue and EC2.
- **Maintenance overhead:** Multiple services and infrastructure components to manage.
- **Scalability:** Growing data volumes require efficient distributed processing.
- **Disconnected analytics:** Separate ingestion, transformation, warehouse and BI tools.

The tutorial explores how a lakehouse architecture can simplify these responsibilities. The legacy AWS architecture is a design scenario, not a migration performed in this repository.

## 🏗️ Architecture

### Legacy Architecture

```text
OLTP System → Python Script → S3 (Data Lake)
            → AWS Lambda / Glue / EC2 → Redshift → BI Tools
```

![Legacy AWS architecture](resources/legacy_architecture.png)

### New Databricks Architecture (Data Lakehouse)

```text
OLTP System → Python Script → S3 / Raw Data
            → Databricks (Bronze → Silver → Gold) → Databricks BI / Genie
```

![Databricks lakehouse architecture](resources/databricks_architecture.png)

## Benefits

- Unified data engineering and analytics platform
- Distributed processing with Apache Spark
- Reliable Delta Lake tables with ACID transactions and time travel capabilities
- Centralized data discovery and governance using Unity Catalog
- Analytics-ready data for dashboards and AI-assisted queries

## 📊 Data Model

### Dimension Data

| Entity | Description |
| --- | --- |
| Brands | Brand codes, names and category codes |
| Categories | Product category codes and names |
| Products | Product identifiers, SKUs, attributes, dimensions and ratings |
| Customers | Customer identifiers, phone, country and state; region mapping in Gold |
| Date | Calendar dates, year, quarter, month, week and day attributes |

### Fact Table

- **Order Items:** Transaction identifiers, customer and product IDs, order date/time, quantity, unit price, discount, tax, currency, channel and coupon details.
- **Fact grain:** One order-item line, identified by the order ID and item sequence.

## 🔄 Medallion Architecture

### Bronze Layer (Raw Data)

- Read source CSV files from the Unity Catalog volume.
- Apply source schemas and retain raw records.
- Capture ingestion timestamps and source-file metadata.
- Write raw Delta tables in the `ecommerce.bronze` schema.

### Silver Layer (Cleaned Data)

- Trim whitespace and remove special characters from codes.
- Normalize category codes and text formatting.
- Handle nulls and remove duplicates where specified.
- Standardize product attributes and numeric values.
- Convert strings into appropriate date, timestamp and numeric types.
- Standardize sales channels (web → Website, app → Mobile).

### Gold Layer (Business-Ready Data)

#### Dimension Tables

- `gld_dim_products` — products enriched with brand and category information.
- `gld_dim_customers` — customer records with region mapping.
- `gld_dim_date` — calendar dimension with date ID and reporting attributes.

#### Fact Table

- `gld_fact_order_items` — transaction facts and derived sales measures.

```text
gross_amount    = quantity × unit_price
discount_amount = ceil(gross_amount × discount_pct / 100)
net_amount      = gross_amount − discount_amount + tax_amount
net_amount_inr  = ceil(net_amount × fixed INR exchange rate)
```

Additional transformations include a coupon flag, date ID and fixed tutorial exchange rates for currency normalization.

## 🛠️ Technologies Used

| Technology | Purpose |
| --- | --- |
| Databricks | Lakehouse development platform |
| Apache Spark | Distributed data processing |
| PySpark | Data ingestion and transformation |
| SQL | Dimensional modeling, joins and reporting views |
| Delta Lake | Reliable table storage |
| Unity Catalog | Catalogs, schemas and managed volumes |
| Databricks Workflows | Suggested job orchestration |
| Databricks BI | Suggested dashboard and visualization layer |
| Genie | Natural-language analytics exploration |

## 📁 Project Structure

```text
E-Commerce-Data-Engineering-Project-with-Databricks/
│
├── 0_data/
│   └── ecomm-raw-data/
│       ├── brands/brands.csv
│       ├── category/category.csv
│       ├── customers/customers.csv
│       ├── date/date.csv
│       ├── products/products.csv
│       └── order_items/landing/       # 92 daily CSV files
│
├── 1_codes/
│   └── project_ecommerce/
│       ├── 1_setup/
│       │   └── setup_catalog.ipynb
│       ├── 2_medallion_processing_dim/
│       │   ├── 1_dim_bronze.ipynb
│       │   ├── 2_dim_silver.ipynb
│       │   └── 3_dim_gold.ipynb
│       └── 3_medallion_processing_fact/
│           ├── 1_fact_bronze.ipynb
│           ├── 2_fact_silver.ipynb
│           └── 3_fact_gold.ipynb
│
├── 2_genie_exploration/
│   └── questions.txt
├── 3_dashboard/
│   └── denormalise_table_query.txt
├── resources/
│   ├── databricks_architecture.png
│   └── legacy_architecture.png
└── README.md
```

## 🚀 Setup Instructions

### Prerequisites

- A Databricks workspace with Unity Catalog and suitable PySpark/SQL compute.
- Permissions to create catalogs, schemas, volumes and tables.
- The synthetic e-commerce dataset included in the repository.

### Step 1: Create Catalog and Schemas

Run [setup_catalog.ipynb](1_codes/project_ecommerce/1_setup/setup_catalog.ipynb).

```sql
CREATE CATALOG IF NOT EXISTS ecommerce;
USE CATALOG ecommerce;

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;
CREATE SCHEMA IF NOT EXISTS source_data;
```

Create the `source_data` schema separately if the setup notebook has not already created it.

### Step 2: Upload Data to Unity Catalog

1. Create a managed volume named `raw` under the `ecommerce.source_data` schema.
2. Upload the contents of [0_data/ecomm-raw-data](0_data/ecomm-raw-data).
3. Preserve the entity subfolders and `order_items/landing/` directory.

```text
/Volumes/ecommerce/source_data/raw/
```

### Step 3: Run Bronze Layer Processing

- [1_dim_bronze.ipynb](1_codes/project_ecommerce/2_medallion_processing_dim/1_dim_bronze.ipynb)
- [1_fact_bronze.ipynb](1_codes/project_ecommerce/3_medallion_processing_fact/1_fact_bronze.ipynb)

### Step 4: Run Silver Layer Processing

- [2_dim_silver.ipynb](1_codes/project_ecommerce/2_medallion_processing_dim/2_dim_silver.ipynb)
- [2_fact_silver.ipynb](1_codes/project_ecommerce/3_medallion_processing_fact/2_fact_silver.ipynb)

### Step 5: Run Gold Layer Processing

- [3_dim_gold.ipynb](1_codes/project_ecommerce/2_medallion_processing_dim/3_dim_gold.ipynb)
- [3_fact_gold.ipynb](1_codes/project_ecommerce/3_medallion_processing_fact/3_fact_gold.ipynb)

### Step 6: Create Unified View

Run the SQL in [denormalise_table_query.txt](3_dashboard/denormalise_table_query.txt).

```sql
CREATE OR REPLACE VIEW ecommerce.gold.fact_transactions_denorm AS (
SELECT i.*,
c.year,
c.month_name,
c.day_name,
c.is_weekend,
c.quarter,
c.week,
p.sku, 
p.category_code,
p.category_name,
p.brand_code,
p.brand_name,
p.color,
p.size,
p.rating_count,
extract(HOUR FROM transaction_ts) as hour_of_day
FROM ecommerce.gold.gld_fact_order_items i JOIN ecommerce.gold.gld_dim_date c ON i.date_id = c.date_id
JOIN ecommerce.gold.gld_dim_products p ON i.product_id = p.product_id
);
```

The view combines transaction facts with product and date dimensions.

*Reference example from the linked tutorial repository (not a screenshot of this repository's execution):*

![Reference SQL analytics view](https://github.com/user-attachments/assets/39f9bf6c-5aeb-42b0-b2f4-8125b4ae7e50)

### Step 7: Create BI Dashboard

1. Open Databricks Dashboards and create a new dashboard.
2. Connect the dashboard to `ecommerce.gold.fact_transactions_denorm`.
3. Add charts for monthly sales, category performance, transaction trends by day and hour, and coupon usage.
4. Join the customer dimension in a separate query if regional reporting is required.

*Reference dashboard example (not an executed dashboard from this repository):*

![Reference Databricks BI dashboard](https://github.com/user-attachments/assets/70eea0fb-9cf8-42f4-8fcd-e39705652346)

## 🤖 AI-Powered Insights with Genie

The project includes example questions for exploring e-commerce data using a Genie space.

- How many transactions were made in USD currency?
- What is the monthly revenue in INR?
- Which products generated the highest revenue in August?
- What is the average revenue per customer by channel?
- How is the customer population distributed by country?

See [questions.txt](2_genie_exploration/questions.txt) for the full set. Customer-region questions require the customer dimension to be available to Genie.

*Reference Genie exploration example:*

![Reference Genie analytics](https://github.com/user-attachments/assets/ccb64f14-c351-4f5e-bf59-c819206117da)

## 📈 Key Transformations

### Data Quality Improvements

- Whitespace and character cleaning
- Standardized casing and category codes
- Duplicate removal and null handling
- Numeric, date and timestamp conversions
- Correction of negative rating counts
- Consistent product and calendar attributes

### Business Logic

- Gross, discount, tax and net sales measures
- Currency conversion using fixed rates from the tutorial
- Coupon usage flag
- Customer region mapping
- Weekend and weekday indicators
- Date attributes for monthly and quarterly analysis

### Performance Considerations

- Delta Lake storage and distributed Spark processing
- A denormalized view for simpler analytics queries
- Date partitioning and Z-ordering can be evaluated as future optimizations; they are not configured as verified steps in the notebooks.

## 🔁 Orchestration

Suggested Databricks Workflow task dependencies:

```text
dim_bronze  → dim_silver  → dim_gold ──┐
                                      ├─→ Reporting view / dashboard
fact_bronze → fact_silver → fact_gold ─┘
```

A daily 11 PM schedule can be configured for practice. A deployed job or schedule is not included in the repository. The supplied notebooks use overwrite-mode writes, so execution should occur in a separate learning catalog.

## 📊 Dashboard Features

Suggested business visualizations:

- Monthly revenue trends
- Sales by category and brand
- Day-of-week and hour-of-day sales patterns
- Geographic performance using the customer dimension
- Coupon usage analytics
- Interactive filters for date, category and region

## 🎓 Learning Outcomes

- Medallion Architecture implementation
- CSV ingestion with PySpark
- Data cleansing and schema transformations
- Delta Lake table creation
- Unity Catalog organization
- Dimension and fact table modeling
- SQL joins and denormalized reporting views
- Dashboard and Genie exploration

## 📝 Key Metrics

| Metric | Raw dataset |
| --- | ---: |
| Order-item records | 183,378 |
| Daily order-item CSV files | 92 |
| Customers | 300,000 |
| Products | 50,000 |
| Brands | 52 |
| Categories | 10 |
| Calendar records | 95 |
| Processing layers | 3 |
| Databricks notebooks | 7 |

The source covers August–October 2025. These are raw input counts, not post-transformation or independently verified Databricks execution results.

## 👤 Author & Credits

**Sunny Rai** — tutorial-based data engineering portfolio project.

- Original tutorial: [Codebasics Databricks E-Commerce Data Engineering Project](https://www.youtube.com/watch?v=761SQ9Hxbic)
- Reference repository and illustrative screenshots: [Sahajahanur/E-Commerce-Data-Engineering-Project-with-Databricks](https://github.com/Sahajahanur/E-Commerce-Data-Engineering-Project-with-Databricks)

The project uses supplied tutorial assets with redistribution permission and synthetic data. The original notebooks and datasets are preserved unchanged. This is a learning project; production deployment, dashboard creation and runtime results have not been independently verified.
