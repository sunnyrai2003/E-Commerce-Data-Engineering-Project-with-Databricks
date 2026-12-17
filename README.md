# E-Commerce Data Engineering Project with Databricks

**Portfolio learning project | Sunny Rai (@sunnyrai2003)**

An end-to-end lakehouse practice project that converts daily e-commerce CSV files into validated, analytics-ready Delta tables using Databricks, PySpark and SQL. The objective is to demonstrate data ingestion, cleansing, dimensional modeling, data quality and reporting for a Junior / Associate Data Engineer portfolio.

**Status:** implementation and synthetic sample data are provided; the notebooks have not yet been executed in my Databricks workspace. Run the setup and validation instructions before presenting execution results.

## Architecture

```mermaid
flowchart LR
    A[CSV source data] --> B[Unity Catalog volume]
    B --> C[Bronze Delta tables]
    C --> D[Silver Delta tables]
    D --> E[Gold dimensions and fact]
    E --> F[Denormalized SQL view]
    F --> G[SQL analytics / BI]
```

| Layer | Responsibility |
| --- | --- |
| Bronze | Ingest source CSVs and include ingestion timestamps and source paths. |
| Silver | Trim text, normalize codes and channels, cast types and validate keys and transaction values. |
| Gold | Build product, customer and date dimensions, calculate transaction measures, validate foreign keys and publish a reporting view. |

## Technology stack

- Databricks and Apache Spark (PySpark)
- Delta Lake and Unity Catalog
- SQL and Python
- Git and GitHub

Databricks Jobs, Azure Data Factory, ADLS and Power BI are possible extensions, not implemented deployments.

## Repository structure

```text
0_data/ecomm-raw-data/
  brands/brands.csv
  category/category.csv
  products/products.csv
  customers/customers.csv
  date/date.csv
  order_items/landing/         # 7 daily CSVs
1_codes/project_ecommerce/
  1_setup/setup_catalog.ipynb
  2_medallion_processing_dim/
    1_dim_bronze.ipynb
    2_dim_silver.ipynb
    3_dim_gold.ipynb
  3_medallion_processing_fact/
    1_fact_bronze.ipynb
    2_fact_silver.ipynb
    3_fact_gold.ipynb
sql/analytics.sql
README.md
```

## Dataset

Newly generated illustrative records, not real customer or company data. The input contains 4 categories, 4 brands, 12 products, 30 fictitious customers, 7 calendar dates and 168 order lines across 84 orders. Intentional category-code variants and one negative rating count exercise the cleaning logic. All transactions are in INR; no FX conversion is implemented.

## Run in Databricks

1. Use a Unity Catalog-enabled workspace with permission to create catalogs, managed volumes and Delta tables. Use a recent Spark 3.5+ compatible runtime or appropriate serverless compute.
2. Import the seven notebooks or clone this GitHub repository as a Databricks Git folder.
3. Run `1_setup/setup_catalog.ipynb` to create the catalog, schemas and raw volume.
4. Upload the **contents** of `0_data/ecomm-raw-data/` into `/Volumes/ecommerce/source_data/raw/`, preserving the entity folders and daily landing paths.
5. Run dimension notebooks in Bronze → Silver → Gold order.
6. Run fact notebooks in Bronze → Silver → Gold order. Gold fact processing requires the Gold dimensions.
7. Run `sql/analytics.sql` with a SQL warehouse or use a SQL notebook. Compare validation counts with the expected sample results below.

This implementation uses a full snapshot refresh: each stage overwrites its own target Delta table. Use an isolated learning catalog; do not point it at production tables. Rerunning with the same source files should not create duplicate records. True incremental ingestion, checkpoints, slowly changing dimensions and scheduled orchestration are future improvements.

## Data model and KPIs

Fact grain: one order item, identified by `order_item_id`. The fact joins to product, customer and date dimensions by their natural identifiers. Gold products include category and brand descriptions.

- Gross amount = quantity × unit price
- Discount amount = gross amount × discount rate
- Net amount = gross amount − discount amount
- Tax amount = net amount × tax rate
- Sales amount = net amount + tax amount

The reporting view is `ecommerce.gold.fact_transactions_denorm`. The sample SQL covers sales by category, daily sales, order counts, and post-load checks.

Expected sample validation (calculated from the generated CSVs, not an observed Databricks run):

| Check | Expected |
| --- | ---: |
| Gold fact rows | 168 |
| Reporting view rows | 168 |
| Distinct orders | 84 |
| Units sold | 336 |
| Total sales (INR, including tax) | 177376.56 |

## What to demonstrate in an interview

Explain Bronze/Silver/Gold responsibilities, why Delta is useful, schema casting, uniqueness checks, referential integrity, fact grain, and how the SQL reporting view supports BI. Add your own Databricks run screenshots and document any changes after testing.

## Credits and reuse

Project layout and learning context inspired by:

- [Codebasics Databricks e-commerce tutorial](https://www.youtube.com/watch?v=761SQ9Hxbic)
- [Sahajahanur's reference GitHub repository](https://github.com/Sahajahanur/E-Commerce-Data-Engineering-Project-with-Databricks)

The public reference did not declare a reuse license when checked on 17 December 2026. The notebooks, synthetic data and documentation in this repository are newly generated for this learning project, not copied from the reference. No third-party screenshots, datasets or notebook contents are redistributed. This is a tutorial-inspired portfolio project, not a claim of commercial deployment or professional project experience.
