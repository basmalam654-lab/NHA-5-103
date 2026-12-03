# Global Shipping Disruption Analytics

How disruptions affect global shipping chokepoints, using IMF PortWatch data: daily vessel transits for 28 chokepoints, the chokepoint list, and natural-disaster disruption events. The output is a Power BI dashboard covering 2019 to the snapshot date, for a shipping and logistics manager and an executive finance manager.

**Read `docs/CONSTANTS.md` first.** It lists the values (names, keys, grain, formats) that everything else relies on.

## Architecture

```
CSV files (data/raw)
   -> scripts/load_staging.py     loader script loads the CSVs into staging
   -> dbt: bronze                 latest version per key, typed columns
   -> dbt: silver                 cleaned and enriched tables
   -> dbt: gold                   star schema (facts, dimensions, bridge)
   -> Power BI                    data model, DAX, dashboard
```

## Phases

| Phase | Tools |
|---|---|
| 1. Warehouse | SQL Server + Python loader + dbt (staging, Bronze, Silver, Gold, validation tests) |
| 2. Dashboard | Power BI (data model, DAX and KPIs, Executive Overview, detail pages) |

## Folders

```
data/raw/snapshot_2026-11-15/   frozen source CSV files
scripts/                        load_staging.py (CSV -> staging schema)
sql/setup/                      create_database.sql
dbt_project/                    models (sources, bronze, silver, gold), macros, tests
python/notebooks/               analysis notebooks
python/src/                     shared Python code
powerbi/                        the .pbix file
docs/                           CONSTANTS.md, project documents, schema, data dictionary
```

## Setup (once)

1. Install SQL Server (or have access to the server), ODBC Driver 18 for SQL Server, and Python.
2. Create a virtual environment and install packages:
   `python -m venv .venv`, activate it, then `pip install -r requirements.txt`
3. Set the connection variables `server_address`, `server_user_name`, `server_password`.
4. Copy `dbt_project/profiles.example.yml` to your dbt folder as `profiles.yml`.
5. Create the database once: run `sql/setup/create_database.sql`.

## Run the pipeline

```
# 1. Load the raw CSV files into the staging schema (safe to repeat: unchanged rows are skipped)
python scripts/load_staging.py --dataset all

# 2. Build Bronze, Silver and Gold, then test
cd dbt_project
dbt deps
dbt run
dbt test                              # schema tests + row-count check
dbt test --select tag:validation      # the 15 validation queries (v01 to v15)
```

## Data validation

`dbt_project/tests/validation/` has 15 queries (v01 to v15) that compare row counts and totals across Bronze, Silver and Gold, check for duplicate grain, negative or inconsistent measures, dimension integrity, and orphan events. `tests/assert_bronze_row_counts_match_staging.sql` checks Bronze against staging.

## Rules

1. Rule values (baseline window, recovery rule and so on) live in one place only; do not copy numbers into code.
2. Gold table and column names are frozen; changing them affects the Power BI model.
3. No passwords, `profiles.yml` or `.env` files inside the project folder.
