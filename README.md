# Energy x GDP Data Engineering Project (single Google Colab notebook)

**Course:** Data Engineering, Badr University in Assiut, Fall 2026 - Prof. Abdel-Rahman Hedar  
**Team members:** _(write names here)_

All code lives in **`DataEngineering_Final_Project.ipynb`**. No Python modules are imported from other files.

## Data and licences
| Source | Format | Licence | Link |
|---|---|---|---|
| Our World in Data - Energy | CSV | CC BY 4.0 | https://catalog.ourworldindata.org/energy/owid_energy.csv |
| World Bank GDP per capita (NY.GDP.PCAP.CD) | JSON API | CC BY 4.0 | https://api.worldbank.org/v2/country/all/indicator/NY.GDP.PCAP.CD?format=json&per_page=20000&date=1980:2025 |

Join key: ISO-3 country code + year. Public aggregate statistics - no personal data.

## How to run (Google Colab)
1. Upload `DataEngineering_Final_Project.ipynb` to Colab (File > Upload notebook).
2. *(optional)* Upload the two source files (or this project ZIP) in the Files panel. If nothing is found, the notebook asks for an upload and finally downloads the sources from the URLs above.
3. Runtime > **Run all**. PostgreSQL is installed automatically with `apt-get` if no server is reachable.
4. The finished submission folder is written to `/content/DE_Project/submission` and zipped as `/content/DE_Project/DataEngineering_Submission.zip`.

**External PostgreSQL:** set `DW_HOST`, `DW_PORT`, `DW_NAME`, `DW_USER`, `DW_PASSWORD` (or `DW_DSN`) before running Section 3.  
**Other settings:** `DE_WORKDIR` (workspace folder), `DE_SOURCE_DIR` (extra folder to search for the data files).

## Notebook sections
1 Overview - 2 Setup - 3 Config - 4 Source loading - 5 EDA - 6 Architecture - 7 Ingestion - 8 Bronze - 9 Cleaning - 10 Data quality - 11 Quarantine - 12 Silver - 13 Gold - 14 PostgreSQL - 15 Star schema - 16 Dimensions - 17 Fact - 18 Pipeline orchestration - 19 Incremental/watermark - 20 Idempotency - 21 Quality tests - 22 SQL analytics - 23 Dashboard - 24 Logs - 25 Results - 26 Export - 27 Checklist.

## Key design decisions
* **Grain:** one row per OWID country per year. An inner join with World Bank GDP gives only 8,597 rows (< 10,000), so GDP is **left-joined** (NULL when missing). Fact rows: **17,480**. Nothing is duplicated or invented.
* **Incremental load:** persistent watermark (highest year loaded, table `etl_watermark`, now **2025**) + `row_hash` comparison to catch revised old rows. Sources are static snapshots, so the snapshot is re-read; only the warehouse load is incremental. Deleted source rows are not detected.
* **Idempotency / safe reruns:** UPSERT on the primary key; dimensions and fact load in one transaction (rolled back on error).

## Folder layout of this submission
`report/` PDF report - `sql/` DDL and queries - `samples/` source samples - `data/` raw, silver, gold, quarantine - `quality/` quality evidence - `execution/` logs and row counts - `diagrams/` figures - `tests/` test evidence
