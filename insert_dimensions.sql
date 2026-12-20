-- Idempotent dimension loads from the staging table (stg_fact = this run's delta rows).
INSERT INTO dim_year (year_key, decade, century, period)
SELECT DISTINCT year, (year / 10) * 10, ((year - 1) / 100) + 1,
       CASE WHEN year < 1900 THEN 'pre-1900' WHEN year < 1980 THEN '1900-1979' ELSE '1980-present' END
FROM stg_fact
ON CONFLICT (year_key) DO NOTHING;

INSERT INTO dim_country (iso3, country_name)
SELECT DISTINCT ON (iso3) iso3, country_name FROM stg_fact ORDER BY iso3, year DESC
ON CONFLICT (iso3) DO UPDATE SET country_name = EXCLUDED.country_name
WHERE dim_country.country_name IS DISTINCT FROM EXCLUDED.country_name;
