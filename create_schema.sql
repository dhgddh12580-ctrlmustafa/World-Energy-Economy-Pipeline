-- Star schema for the Energy x GDP warehouse (PostgreSQL). search_path is set by the pipeline.
CREATE TABLE IF NOT EXISTS dim_country (
    country_key   SERIAL       PRIMARY KEY,
    iso3          CHAR(3)      NOT NULL UNIQUE,
    country_name  VARCHAR(100) NOT NULL
);
CREATE TABLE IF NOT EXISTS dim_year (
    year_key  SMALLINT    PRIMARY KEY CHECK (year_key BETWEEN 1700 AND 2100),
    decade    SMALLINT    NOT NULL,
    century   SMALLINT    NOT NULL,
    period    VARCHAR(20) NOT NULL
);
-- GRAIN: one row per country per year
CREATE TABLE IF NOT EXISTS fact_energy_gdp (
    country_key                 INTEGER       NOT NULL REFERENCES dim_country (country_key),
    year_key                    SMALLINT      NOT NULL REFERENCES dim_year (year_key),
    population                  BIGINT        CHECK (population >= 0),
    total_energy_twh            NUMERIC(14,3) CHECK (total_energy_twh >= 0),
    total_energy_per_capita_kwh NUMERIC(14,2) CHECK (total_energy_per_capita_kwh >= 0),
    electricity_demand_twh      NUMERIC(12,3) CHECK (electricity_demand_twh >= 0),
    fossil_share_pct            NUMERIC(7,3)  CHECK (fossil_share_pct BETWEEN 0 AND 100),
    renewables_share_pct        NUMERIC(7,3)  CHECK (renewables_share_pct BETWEEN 0 AND 100),
    low_carbon_share_pct        NUMERIC(7,3)  CHECK (low_carbon_share_pct BETWEEN 0 AND 100),
    gdp_per_capita_usd          NUMERIC(14,2) CHECK (gdp_per_capita_usd > 0),
    row_hash                    VARCHAR(24)   NOT NULL,
    loaded_at                   TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at                  TIMESTAMPTZ   NOT NULL DEFAULT now(),
    PRIMARY KEY (country_key, year_key)
);
CREATE INDEX IF NOT EXISTS ix_fact_year ON fact_energy_gdp (year_key);

CREATE TABLE IF NOT EXISTS stg_fact (
    iso3 CHAR(3), country_name VARCHAR(100), year SMALLINT,
    population NUMERIC, total_energy_twh NUMERIC, total_energy_per_capita_kwh NUMERIC,
    electricity_demand_twh NUMERIC, fossil_share_pct NUMERIC, renewables_share_pct NUMERIC,
    low_carbon_share_pct NUMERIC, gdp_per_capita_usd NUMERIC, row_hash VARCHAR(24)
);
CREATE TABLE IF NOT EXISTS quarantine_records (
    source TEXT, rule_id TEXT, reason TEXT, country TEXT, iso_code TEXT, year INTEGER, record_json TEXT
);
CREATE TABLE IF NOT EXISTS etl_watermark (
    source TEXT PRIMARY KEY, watermark_year INTEGER, last_run_at TIMESTAMPTZ, rows_in_last_run INTEGER
);
CREATE TABLE IF NOT EXISTS etl_run_log (
    run_id TEXT, task TEXT, status TEXT, duration_s NUMERIC(10,3), detail TEXT, logged_at TIMESTAMPTZ DEFAULT now()
);
