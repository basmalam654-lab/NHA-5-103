# Global Shipping Disruption Analytics 🚢

<p align="center">
  <img src="docs/images/infographic.png" alt="Dashboard overview page" width="100%">
</p>

**An end-to-end analytics project that turns raw IMF PortWatch shipping data into a SQL Server data warehouse (Python + dbt) and an interactive Power BI dashboard, measuring which maritime chokepoints the world depends on, how hard crises hit them, and how long traffic takes to recover.**

<p align="center">
  <img src="docs/images/01_overview.png" alt="Dashboard overview page" width="100%">
</p>

---

## Contents
[Business problem](#-business-problem) · [Key findings](#-key-findings) · [Dashboard](#-dashboard) · [Architecture](#-architecture) · [Data model](#-data-model) · [Method](#-method-baseline-drop-and-recovery) · [Data quality](#-data-quality) · [How to run](#-how-to-run) · [Project structure](#-project-structure) · [Limitations](#-limitations) · [Team](#-team)

---

## 📌 At a glance

| | |
|---|---|
| **Chokepoints analysed** | 28 |
| **Period** | 2019-01-01 to 2026-11-15 (2,876 days) |
| **Daily records** | 80,528 (ships and capacity by vessel type) |
| **Disruption events** | 132 in the source, 3 linked directly to chokepoints |
| **Warehouse** | Staging → Bronze (3) → Silver (4) → Gold (7 tables, star schema) |
| **Quality checks** | dbt schema tests + 15 cross-layer validation queries |
| **Dashboard** | 5 pages in Power BI |

---

## 🎯 Business problem

When a critical passage such as the Suez Canal or the Strait of Hormuz is disrupted, vessel traffic can shift far beyond the original location. The challenge is to **measure** that impact, not just observe it.

The project answers four questions for two audiences, an **executive manager** (which routes put us at risk?) and a **shipping and logistics manager** (how much did traffic fall, where did it go, and how long did recovery take?):

1. **Impact:** how do major crises affect vessel traffic?
2. **Variation:** how does the impact differ across chokepoints?
3. **Magnitude:** how large is the drop compared with normal traffic?
4. **Recovery:** how many days does it take for traffic to return to normal?

---

## 🔑 Key findings

**Where the world depends on**
- The **top 5 chokepoints carry 51.2% of all ship traffic**: Taiwan Strait (12.3%, about 243 ships a day), Korea Strait, Malacca Strait, Bohai Strait and Dover Strait.
- Taiwan Strait ranks as the most exposed chokepoint on the vulnerability score.
- The chokepoints that actually had crises are **not the biggest ones**: Hormuz ranks 8th, Cape of Good Hope 10th and Bab el-Mandeb 11th on the vulnerability score over the whole period.
- About **60% of the vessels crossing the Strait of Hormuz are tankers**, which makes it an energy-supply route.

**What happened in the three events linked to chokepoints**

| Event | Chokepoint | Traffic change vs. normal | Status at 2026-11-15 |
|---|---|---|---|
| Red Sea tensions (from 2023-12-16) | Bab el-Mandeb Strait | about -45% | Not recovered |
| | Suez Canal | about -31 to -32% | Not recovered |
| | Cape of Good Hope | about +44% (gain) | Traffic gained, no recovery time |
| Panama Canal restrictions (2023-11-03 to 2024-08-05) | Panama Canal | -25.7% (30.5 to 22.7 ships/day) | **Recovered after 249 days** |
| Hormuz-26 (from 2026-03-01) | Strait of Hormuz | more than -90% | Not recovered |

- Traffic at Suez and Bab el-Mandeb fell while the Cape of Good Hope rose at the same time, which is **consistent with ships rerouting** around Africa. The data shows timing, not proof of cause.
- Recovery is slow: Panama took **249 days**, and the Red Sea and Hormuz events had not recovered by the end of the data.

**What it means for decision-makers**
- Supply-risk planning should focus on the few high-traffic chokepoints, but historical disruption has hit mid-sized passages, so both groups need monitoring.
- Plan for crises that last months, not weeks.
- Energy exposure is concentrated: a Hormuz disruption mainly affects tanker flows.

> Rounded values are shown for the Red Sea and Hormuz events. Exact figures are on the Recovery page of the dashboard.

---

## 📊 Dashboard

Built for non-technical managers, with a consistent layout: title, KPI cards, analysis on the left, filters on the right.

| # | Page | What it answers |
|---|---|---|
| 1 | **Overview** | KPI cards, daily traffic from 2019 to today, vessel mix and traffic by chokepoint |
| 2 | **Chokepoint vulnerability** | Which of the 28 chokepoints are most exposed, how concentrated traffic is, and what types of vessels pass through |
| 3 | **Disruption events** | Which events hit which chokepoints, by event, vessel type and date |
| 4 | **Recovery** | Baseline vs crisis traffic, % drop, recovery status and days to recover |
| 5 | **Alternative routes** | Whether traffic moved to other routes, and recommendations |

<p align="center">
  <img src="docs/images/02_vulnerability.png" alt="Chokepoint vulnerability page" width="100%">
</p>
<p align="center">
  <img src="docs/images/03_disruption_events.png" alt="Disruption events page" width="100%">
</p>
<p align="center">
  <img src="docs/images/04_recovery.png" alt="Recovery page" width="100%">
</p>
<p align="center">
  <img src="docs/images/05_alternative_routes.png" alt="Alternative routes page" width="100%">
</p>

---

## 🏗️ Architecture

```mermaid
flowchart LR
    A[IMF PortWatch<br/>3 CSV files] --> B[Python loader<br/>incremental, row hashes]
    B --> C[(staging<br/>raw history)]
    C --> D[Bronze<br/>typed, latest version]
    D --> E[Silver<br/>cleaned and enriched]
    E --> F[Gold<br/>star schema]
    F --> G[Power BI<br/>model, DAX, dashboard]
```

Staging, Bronze, Silver and Gold are schemas in the SQL Server database `global_shipping_dw`. dbt builds Bronze, Silver and Gold.

| Layer | Content |
|---|---|
| **Staging** | Raw CSV data in text columns, append-only, with audit columns (`_row_id`, `_loaded_at`, `_batch_id`, `_source_file`, `_row_hash`). A changed row is added as a new version. |
| **Bronze** | Latest version of each row, with real data types. |
| **Silver** | Cleaned and enriched: date attributes, location joins, derived ratios, and affected ports split into one row each. |
| **Gold** | Star schema used by Power BI: two fact tables, four dimensions and one event bridge. |

**Why Python?** The loader ingests the files in batches, detects new or changed rows with hashes and appends them, so reruns are safe and history is kept.
**Why dbt?** Modular SQL models, `ref()` dependencies, reusable macros, YAML documentation and tests.

---

## 🗂️ Data model

Gold layer, star schema:

```mermaid
erDiagram
    dim_date ||--o{ fact_daily_summary : date_key
    dim_chokepoint ||--o{ fact_daily_summary : chokepoint_id
    dim_date ||--o{ fact_daily_transit : date_key
    dim_chokepoint ||--o{ fact_daily_transit : chokepoint_id
    dim_vessel_type ||--o{ fact_daily_transit : vessel_type_id
    dim_event ||--o{ bridge_event_chokepoint : event_id
    dim_chokepoint ||--o{ bridge_event_chokepoint : chokepoint_id
```

| Table | One row per |
|---|---|
| `fact_daily_summary` | chokepoint per day |
| `fact_daily_transit` | chokepoint per day per vessel type |
| `dim_chokepoint` | chokepoint |
| `dim_date` | calendar day |
| `dim_vessel_type` | vessel type (container, dry bulk, general cargo, RoRo, tanker) |
| `dim_event` | disruption event |
| `bridge_event_chokepoint` | event and chokepoint pair |

The full ERD is in [`docs/schema/Gold_Layer_ERD.png`](docs/schema/Gold_Layer_ERD.png) and the specification in `docs/schema/`. Keys, formats and grain are listed in [`docs/CONSTANTS.md`](docs/CONSTANTS.md).

---

## 🧮 Method: baseline, drop and recovery

The rules were chosen after a sensitivity check and are used on every page:

- **Baseline:** average ships per day over the **60 days before** the event start.
- **Crisis window:** the **60 days from** the event start. Drop = 1 − window average ÷ baseline. A negative drop is shown as a gain.
- **Recovery:** the 7-day average is at or above **90% of baseline for 14 days in a row**. Recovery time is counted in days from the event start. If it never happens, the status is "not recovered".
- **Metric:** ships per day (`n_total`), not estimated capacity.

What the sensitivity check showed:
- Baseline length (30, 60 or 90 days) barely changes the drop (under 1.5 points).
- Window length changes it a lot: for Suez, 9.8% with a 14-day window and 31.6% with a 60-day window. The drop builds up gradually, so a short window understates it.
- A rule of "100% of baseline for 3 days" gives a false quick recovery because daily numbers are noisy.

---

## 🛠️ Tech stack

| Tool | Used for |
|---|---|
| **SQL Server** | Data warehouse (`global_shipping_dw`) |
| **Python** (`pyodbc`) | Incremental loader |
| **dbt** (`dbt-core`, `dbt-sqlserver`, `dbt_utils`) | Bronze, Silver and Gold models, tests, documentation |
| **Power BI** | Data model, DAX measures, dashboard |

---

## 🚀 How to run

**Setup (once)**
1. Install SQL Server (or have access to a server), ODBC Driver 18 for SQL Server and Python.
2. Create a virtual environment and install packages:
   ```bash
   python -m venv .venv
   source .venv/bin/activate        # Windows: .venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. Set the connection variables `server_address`, `server_user_name` and `server_password`.
4. Copy `dbt_project/profiles.example.yml` to your dbt folder as `profiles.yml`.
5. Create the database by running `sql/setup/create_database.sql`.

**Run the pipeline**
```bash
# 1. Load the CSV files into staging (safe to repeat: unchanged rows are skipped)
python scripts/load_staging.py --dataset all

# 2. Build Bronze, Silver and Gold, then test
cd dbt_project
dbt deps
dbt run
dbt test                              # schema tests + row-count check
dbt test --select tag:validation      # the 15 validation queries
```

**Open the dashboard:** open the `.pbix` file in `powerbi/` with Power BI Desktop and point it to your SQL Server `gold` schema.

---

## 📁 Project structure

```
data/raw/snapshot_2026-11-15/   frozen source CSV files
scripts/                        load_staging.py (CSV -> staging)
sql/setup/                      create_database.sql
dbt_project/
  models/                       sources, bronze, silver, gold
  macros/                       latest_version and test helpers
  tests/validation/             v01 to v15 validation queries
powerbi/                        Power BI report (.pbix)
docs/                           CONSTANTS.md, schema, data dictionary, project documents
```
---

## 👥 Team

### Project phases

| Phase | Tools | What happens |
|---|---|---|
| 1. Data warehouse | Python, SQL Server, dbt | Python loads the CSV files into staging and starts the dbt project. dbt builds Bronze, Silver (cleaning) and Gold (facts and dimensions), then testing and validation |
| 2. Dashboard | Power BI | Dashboard pages built on the Gold star schema, with DAX measures, KPIs and filters |

### Who did what

| Member | Phase 1: Data warehouse | Phase 2: Dashboard |
|---|---|---|
| 1. Shahd Waheed | dbt Bronze layer | **Overview** page |
| 2. Basmala Mahmoud | dbt Bronze layer | **Chokepoint vulnerability** page |
| 3. Tasbeeh Mohamed | Python data loading for dbt, Silver layer (cleaning) | **Disruption events** page |
| 4. Aisha Taher | Gold layer (facts and dimensions) | **Recovery** page |
| 5. Abrar Mohamed | Testing and validation queries | **Alternative routes** page and the project presentation |

---

## 📚 Data source

Data comes from the [IMF PortWatch](https://portwatch.imf.org) platform (daily chokepoint transits, chokepoint metadata and disruption events). Please follow PortWatch's terms of use and citation requirements when reusing the data. Snapshot date: **15 November 2026**.
