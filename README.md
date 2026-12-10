# Retail Sales Data Warehouse (MySQL)

A small, end-to-end data warehouse project. Raw CSV sales files are loaded into MySQL, cleaned, validated and modelled as a **star schema**, with **SCD Type 2** to keep customer history. SQL reports run on top of the model.

## Pipeline

```
CSV files -> stg_sales -> clean_sales -> dimensions -> fact_sales -> reports
                |
                +-> rejected_sales (bad rows with a reason)
```

| Stage | Table(s) | What happens |
|---|---|---|
| Staging | `stg_sales` | The CSV is loaded as-is, with every column as `VARCHAR`, so bad data cannot break the import. |
| Cleaning | `clean_sales` | Trim spaces, fix city capitalisation, remove duplicates, convert data types. |
| Rejects | `rejected_sales` | Rows with a missing customer ID or a quantity of zero or less are saved with a reject reason. |
| Dimensions | `dim_customer`, `dim_product`, `dim_store`, `dim_date` | Loaded from the clean data, safe to re-run. |
| Fact | `fact_sales` | Measures plus surrogate keys, loaded with a date-range join to the customer dimension. |
| Reports | - | Sales by city, category, month and top products. |

## Star schema

```
     dim_customer        dim_product
              \            /
               \          /
                fact_sales
               /          \
              /            \
        dim_store          dim_date
```

**Grain:** one row in `fact_sales` is one order of one product.

| Table | Type | Notes |
|---|---|---|
| `dim_customer` | SCD Type 2 | `start_date`, `end_date`, `is_current` keep city history |
| `dim_product` | SCD Type 1 | name and category are overwritten |
| `dim_store` | SCD Type 1 | store name is overwritten |
| `dim_date` | Date dimension | key is built as `YYYYMMDD` |
| `fact_sales` | Fact | quantity, unit_price, total_amount |

## Folder structure

```
retail-sales-dwh/
├── data/
│   ├── sales_jan.csv
│   └── sales_feb_mar.csv
├── sql/
│   ├── 00_setup.sql          database and table creation (run once)
│   ├── 01_staging.sql        empty staging, check the import
│   ├── 02_cleaning.sql       load clean_sales
│   ├── 03_rejects.sql        load rejected_sales
│   ├── 04_dimensions.sql     load the four dimensions (SCD 1 and 2)
│   ├── 05_fact.sql           load fact_sales
│   └── 06_reports.sql        report queries
├── output/                   result screenshots
└── README.md
```

## How to run

1. Run `00_setup.sql` **once** to create the database and all tables.
2. For each CSV file (January first, then February and March):
   1. Run `TRUNCATE TABLE stg_sales;`
   2. Import the CSV into `stg_sales` (MySQL Workbench: Table Data Import Wizard).
   3. Run `02_cleaning.sql`, `03_rejects.sql`, `04_dimensions.sql`, then `05_fact.sql`.
3. Run `06_reports.sql`.

The load scripts are safe to re-run: they use `NOT EXISTS` checks, so existing records are not duplicated.

## Key concepts demonstrated

- Staging layer with raw `VARCHAR` columns
- Data cleaning: `TRIM`, `CAST`, `DISTINCT`, string functions
- Data quality: rejected rows with reasons
- Surrogate keys and natural keys
- SCD Type 1 (overwrite) and SCD Type 2 (history)
- Date-range join, so each sale links to the customer version valid on its order date
- Re-runnable (idempotent) loads
- Star-schema aggregations with `GROUP BY`, `ORDER BY` and `LIMIT`

## Expected results after both files

| Check | Result |
|---|---|
| Rows in `fact_sales` | 5 |
| Total sales | 57,400 |
| Rows in `dim_customer` | 4 (Arun has two: Salem, then Coimbatore) |
| Rows in `rejected_sales` | 2 (order 2005: negative quantity, order 2006: missing customer ID) |
| Sales by category | Electronics 56,500, Stationery 900 |
| Sales by month | January 56,300, February 500, March 600 |

Arun's January order stays under **Salem** in the city report, even though he later moved to Coimbatore. This is SCD Type 2 keeping history correct.

## Tools

MySQL 8 and MySQL Workbench.

## Possible improvements

- Replace the manual CSV import with a Python script
- Use window functions (`ROW_NUMBER`) to rebuild customer history from a single file
- Add data quality checks and load logging
- Schedule the pipeline with Airflow
