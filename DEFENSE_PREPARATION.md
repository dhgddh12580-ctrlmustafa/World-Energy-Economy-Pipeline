# Defense Preparation

## 1. Two-minute pitch
We built an automated pipeline that joins **Our World in Data energy statistics (CSV)** with **World Bank GDP per capita (JSON)** on ISO-3 code + year.
Data flow: Bronze (raw copy, SHA-256 verified) -> Silver (cleaned Parquet + 13 quality rules + quarantine) -> Gold (analytics tables) -> PostgreSQL star schema
(`fact_energy_gdp`, `dim_country`, `dim_year`) -> SQL analytics, dashboard and report. The fact table holds **17,480** rows; **4,774** records were quarantined with reasons.

## 2. Live demo order (each member should be able to do this)
1. Restart runtime, run Sections 1-3 (setup/config). 2. Run Section 4 (sources found/validated). 3. **Section 18 last cell** - runs the whole pipeline; show the task table and log.
4. Section 20 - second run: 0 rows inserted, same checksum. 5. Section 19 - incremental test (watermark 2022 -> 2025). 6. Section 22 - SQL results; Section 23 - dashboard.

## 3. Questions you may be asked - and the answers (with this project's real numbers)
**Why is the grain country x year and why a LEFT join?** The inner join has only 8,597 rows (< 10,000) because the World Bank series starts in 1980. Left join keeps all 17,480 real OWID rows; GDP is NULL when missing. We never duplicate rows.  
**What is the watermark?** The highest year loaded from OWID, stored in `etl_watermark` (now 2025). New years are always above it; revisions to old years are caught by comparing `row_hash`.  
**Why also a hash if you have a watermark?** A watermark alone misses corrections to already-loaded years. Our simulated revision test updated exactly 3 rows.  
**What does idempotent mean here?** Running twice gives the same warehouse: second run inserted 0 and updated 0 rows; checksum identical.  
**How do you guarantee no duplicates?** Composite primary key (country_key, year_key) + `INSERT ... ON CONFLICT DO UPDATE ... WHERE row_hash differs`.  
**What if the load fails half-way?** Dimensions, fact and watermark are one transaction; the rollback test left 0 rows and a rerun succeeded.  
**Which quality rules exist?** 13 rules: not-null, ISO format, year range, uniqueness, non-negative, share 0-100, and referential integrity (World Bank ISO must exist in valid OWID countries). Each rule's failed rows are counted and quarantined with the reason.  
**Why were 2,014 OWID rows quarantined?** They have no ISO code - they are regional/world aggregates (e.g. 'World'), not countries.  
**Why were World Bank rows quarantined?** 230 income-group aggregates have no ISO code; 2,530 rows belong to codes that are not countries in OWID (regional aggregates such as 'World').  
**Why Parquet?** Typed, compressed, columnar; keeps data types that CSV loses.  
**ETL or ELT?** ETL for cleaning/validation (row-level reasons); ELT-style set-based SQL for dimension and fact upserts.  
**What does the data say?** In 2024 China used 44,106 TWh (26.9% of the listed total). GDP vs energy per person has log-log r between 0.859 and 0.914 (association, not causation).  
**What would change at 100x data?** PySpark/DuckDB instead of pandas, partitioned Parquet, MERGE inside the database, Airflow with retries and alerts.

## 4. Honest limitations (say them before they are asked)
* Static snapshots: no server-side change filter; deletions are not detected.
* 1984->1985 jump in total energy is a coverage effect (more reporting countries), not growth.
* Renewable-share analysis (Q5) uses only countries with both values in 2022; GDP is in current US$.
* The notebook was developed and tested outside Colab; run it once in Colab before the defense (see FINAL_ACCEPTANCE_CHECKLIST.md).
* Screenshots are not generated automatically - take them from your own live run.

## 5. Where to find things in the notebook
Cleaning rules: Section 9 - quality rules: 10 - quarantine: 11 - star schema DDL: 15 - incremental logic: 16 & 19 - orchestration: 18 - tests: 19-21 - SQL: 22.
