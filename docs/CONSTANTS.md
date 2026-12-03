# Project Constants - Global Shipping Disruption Analytics

These values are the same for everyone. Do not change them without agreeing as a team.

## 1. Data snapshot (frozen - never re-download)

| Item | Value |
|---|---|
| Folder | `data/raw/snapshot_2026-11-15/` |
| Daily file | `Daily_Chokepoints_Data.csv` - 80,528 rows, 21 columns |
| Chokepoints file | `PortWatch_chokepoints_database.csv` - 28 rows |
| Events file | `portwatch_disruptions_database.csv` - 132 rows |
| Date range | 2019-01-01 to 2026-11-15 (2,876 days x 28 chokepoints) |

## 2. Architecture

| Item | Value |
|---|---|
| Layers | CSV -> staging (Python loader) -> Bronze (dbt) -> Silver (dbt) -> Gold (dbt) -> Power BI |
| Database name | `global_shipping_dw` |
| Schemas | `staging`, `bronze`, `silver`, `gold` |
| dbt profile name / target | `global_shipping_dw` / `dev` |
| Staging | Append-only. Every column is text. Audit columns: `_row_id`, `_loaded_at`, `_batch_id`, `_source_file`, `_row_hash`. A changed row is added as a new version. |
| Bronze | Latest version per key (highest `_row_id`), columns cast to real types. Audit columns are kept. |
| Silver | Cleaned, renamed and enriched tables. |
| Gold | Star schema used by Power BI. |

## 3. Grain (one row means...)

| Table | One row per |
|---|---|
| `fact_daily_summary` | chokepoint per day |
| `fact_daily_transit` | chokepoint per day per vessel type |
| `dim_chokepoint` | chokepoint |
| `dim_date` | calendar day |
| `dim_vessel_type` | vessel type |
| `dim_event` | event |
| `bridge_event_chokepoint` | event + chokepoint pair |

## 4. Naming rules

- Table prefixes: `dim_`, `fact_`, `bridge_`; Silver tables start with `silver_`, Bronze with `bronze_`.
- Notebooks are numbered: `01_data_quality`, `02_feature_engineering`, `03_univariate_eda`, `04_bivariate_multivariate_eda`, `05_business_insights`.

## 5. Keys and columns

| Item | Value |
|---|---|
| Chokepoint code | Source `portid`, text like `chokepoint1`. Silver column `chokepoint_id` still holds this code. |
| Chokepoint key (Gold) | `dim_chokepoint.chokepoint_id`, a number taken from the code (`chokepoint1` -> 1). `chokepoint_code` keeps the original text. |
| Date key | `date_key`, integer like `20261028` |
| Event key | `event_id` (the raw `eventid`) |
| `dim_chokepoint` columns | `chokepoint_id`, `chokepoint_code`, `chokepoint_name`, `latitude`, `longitude` |
| `dim_date` columns | `date_key`, `full_date`, `year`, `quarter`, `month`, `iso_week`, `week_start_date`, `day`, `day_of_week`, `is_weekend` |
| `dim_vessel_type` | 5 types: container, dry_bulk, general_cargo, roro, tanker (`is_cargo` = 1 for all) |
| `dim_event` columns | `event_id`, `event_type_name`, `event_type`, `event_name`, `alert_level`, `country`, `start_date`, `end_date`, `severity_text`, `latitude`, `longitude` |
| `fact_daily_summary` | `chokepoint_id`, `date_key`, `n_cargo`, `n_total`, `capacity_cargo`, `capacity_total` |
| `fact_daily_transit` | `chokepoint_id`, `date_key`, `vessel_type_id`, `vessel_count`, `capacity` |
| `bridge_event_chokepoint` | `event_id`, `chokepoint_id` |
| Event-to-chokepoint rule | The event's `affectedports` list is split on `;`, and each port id is matched to `chokepoint_code`. |
| Capacity-total check | Compare counts only |

## 6. Date formats

| Source | Raw format | Rule |
|---|---|---|
| Daily file | text `yyyy/mm/dd` | Converted to `DATE` in Bronze. |
| Events file | `M/D/YYYY h:mm AM` | Converted to `DATETIME2` in Bronze; Gold `dim_event` keeps `DATE` only. |

## 7. Tools

| Item | Value |
|---|---|
| ODBC driver | ODBC Driver 18 for SQL Server |
| dbt packages | `dbt_project/packages.yml` (dbt_utils 1.3.2); Python packages in `requirements.txt` |
| SQL Server version | |
| Python version | |
| Power BI Desktop release | |
