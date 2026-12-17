# E-Commerce Data Engineering Project with Databricks

A tutorial-based data engineering portfolio project by Sunny Rai (@sunnyrai2003), demonstrating an end-to-end ecommerce lakehouse using Databricks, PySpark, SQL, Delta Lake and Unity Catalog.

## Project overview

The pipeline processes ecommerce dimension data and daily order-item CSV files through the Bronze, Silver and Gold layers. It standardizes raw data, builds dimensional tables and order-item facts, and publishes an analytics-ready SQL view for reporting and exploration.

![Databricks architecture](resources/databricks_architecture.png)

## Technology stack

- Databricks
- Apache Spark / PySpark
- SQL
- Delta Lake
- Unity Catalog
- Databricks Genie (exploration questions)

## Medallion architecture

| Layer | Processing |
| --- | --- |
| Bronze | Read raw CSVs, add ingestion metadata, and save raw Delta tables. |
| Silver | Clean inconsistent codes, remove duplicates where specified, standardize dates and channels, handle nulls and convert data types. |
| Gold | Build product, customer and date dimensions; create order-item facts, sales measures and INR conversions using the tutorial's fixed FX rates; expose a denormalized SQL view. |

## Repository structure

```text
0_data/
  ecomm-raw-data/
    brands/
    category/
    customers/
    date/
    order_items/
      landing/
    products/
1_codes/
  project_ecommerce/
    1_setup/
      setup_catalog.ipynb
    2_medallion_processing_dim/
      1_dim_bronze.ipynb
      2_dim_silver.ipynb
      3_dim_gold.ipynb
    3_medallion_processing_fact/
      1_fact_bronze.ipynb
      2_fact_silver.ipynb
      3_fact_gold.ipynb
2_genie_exploration/
  questions.txt
3_dashboard/
  denormalise_table_query.txt
resources/
  databricks_architecture.png
  legacy_architecture.png
```

## Source dataset

The supplied dataset is synthetic. The raw data includes 52 brands, 10 categories, 50,000 products, 300,000 customer records, 95 calendar records, and 183,378 order-item records across 92 daily CSV files (August–October 2025). These are raw input counts before transformation.

## Run the project

1. Use a Databricks workspace with Unity Catalog access and compute for PySpark and SQL.
2. Import the notebooks from `1_codes/project_ecommerce/` and run `1_setup/setup_catalog.ipynb` to create the catalog and Bronze, Silver and Gold schemas.
3. Create the `source_data` schema and `raw` volume in the `ecommerce` catalog if they do not already exist. Upload the contents of `0_data/ecomm-raw-data/` into `/Volumes/ecommerce/source_data/raw/`, keeping the source subfolders and `order_items/landing/` path unchanged.
4. Run the dimension notebooks in order: Bronze → Silver → Gold.
5. Run the fact notebooks in order: Bronze → Silver → Gold.
6. Run the view query in `3_dashboard/denormalise_table_query.txt` and explore the questions in `2_genie_exploration/questions.txt`.

## Gold layer

- `ecommerce.gold.gld_dim_products`
- `ecommerce.gold.gld_dim_customers`
- `ecommerce.gold.gld_dim_date`
- `ecommerce.gold.gld_fact_order_items`
- `ecommerce.gold.fact_transactions_denorm`

The order-item fact includes quantities, prices, discounts, tax, net amounts, and INR-converted net amounts. The reporting view adds product and date attributes as well as the hour of the transaction.

## Credits and project status

- [Original Databricks ecommerce tutorial](https://www.youtube.com/watch?v=761SQ9Hxbic)
- [Reference GitHub repository](https://github.com/Sahajahanur/E-Commerce-Data-Engineering-Project-with-Databricks)

All 108 files from the supplied project assets are preserved without code, dataset or image changes, with permission to redistribute as confirmed by the portfolio owner. This is a tutorial-based learning project, not a claim of an original production deployment. The notebooks use overwrite-mode writes; run them in an isolated learning catalog. Runtime execution and resulting table counts have not been independently verified.
