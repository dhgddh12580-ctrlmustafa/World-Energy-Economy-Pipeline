# Final Acceptance Checklist

Generated 2026-12-20 06:46 UTC - environment: Linux-6.18.44-fc-v3140-x86_64-with-glibc2.39 - Colab: False

| Area | Requirement | Status | Evidence |
|---|---|---|---|
| Two sources | Two different formats (CSV + JSON) | **PASS** | Bronze metadata formats |
| Bronze | Raw copies byte-identical to the sources | **PASS** | SHA-256 compared |
| Silver | Silver stored as Parquet | **PASS** | 3 Parquet files |
| Gold | Gold layer tables exist | **PASS** | {'gold_country_year': 17480, 'gold_decade_summary': 33, 'gold_country_latest': 218} |
| Data quality | >= 5 quality rules executed | **PASS** | 13 rules |
| Quarantine | Invalid records quarantined with reasons (file + table) | **PASS** | 4,774 records |
| Warehouse | Star schema: 1 fact + >= 2 dimensions in PostgreSQL | **PASS** | ['dim_country', 'dim_year', 'etl_run_log', 'etl_watermark', 'fact_energy_gdp', 'quarantine_records', 'stg_fact'] |
| Warehouse | Fact table has >= 10,000 rows | **PASS** | 17,480 rows |
| Warehouse | Referential integrity and no duplicate grain keys | **PASS** | 0 orphans / 0 duplicates |
| Pipeline | Task-based pipeline ran successfully in dependency order | **PASS** | 11 tasks |
| Incremental | Persistent watermark + only new rows loaded | **PASS** | watermark in etl_watermark = 2025 |
| Incremental | Change detection (simulated revision) | **PASS** | 3 changed rows updated |
| Idempotency | Second run creates no duplicates / changes | **PASS** | same counts + checksum |
| Idempotency | Failed load rolled back, rerun succeeds | **PASS** | CheckViolation |
| Testing | Quality rule unit tests + reconciliation | **PASS** | 16 + 11 checks |
| Analytics | 3-5 business questions executed with SQL | **PASS** | 5 questions, non-empty results |
| Analytics | Charts and dashboard created | **PASS** | dashboard.png + 5 charts |
| Evidence | Row counts, logs, execution summary | **PASS** | execution/ |
| Deliverable | project_report.pdf has 8-12 pages | **PASS** | 9 pages |
| Deliverable | README, DEFENSE_PREPARATION, SQL files, samples, diagrams | **PASS** | submission/ |
| Notebook | Notebook copy in submission folder | **PASS** | present |
| Notebook | No imports of custom project modules | **PASS** | no import of ingestion/cleaning/... modules |
| Environment | Executed on a fresh Google Colab runtime | **NOT VERIFIED** | this run was NOT in Colab (Linux); run Runtime > Run all in Colab once |
| Environment | Automatic PostgreSQL installation (apt-get) path | **NOT VERIFIED** | only exercised when no server is reachable on a root Linux/Colab runtime |
| Manual | Screenshots of the live run for the defense | **TO DO (manual)** | take them yourself from your own run |
| Manual | Topic registered with the instructor; team names filled in | **TO DO (manual)** | README, report cover |

**Summary:** 22 PASS, 0 FAIL, 2 NOT VERIFIED, 2 manual to-dos.
