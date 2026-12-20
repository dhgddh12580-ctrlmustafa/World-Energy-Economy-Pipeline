-- Business queries executed by the notebook (Section 22)

-- name: Q1_top_energy_consumers
-- Which countries consume the most primary energy (latest year with >=150 reporting countries)?
WITH cov AS (SELECT year_key FROM fact_energy_gdp GROUP BY year_key HAVING COUNT(total_energy_twh) >= 150),
     latest AS (SELECT MAX(year_key) AS y FROM cov)
SELECT RANK() OVER (ORDER BY f.total_energy_twh DESC) AS rank, c.country_name, f.year_key AS year,
       ROUND(f.total_energy_twh, 1) AS total_energy_twh,
       ROUND(100 * f.total_energy_twh / SUM(f.total_energy_twh) OVER (), 1) AS pct_of_all_countries,
       ROUND(f.total_energy_per_capita_kwh, 0) AS kwh_per_person
FROM fact_energy_gdp f JOIN dim_country c USING (country_key), latest
WHERE f.year_key = latest.y AND f.total_energy_twh IS NOT NULL
ORDER BY f.total_energy_twh DESC LIMIT 10;

-- name: Q2_energy_trend
-- How has total energy consumption (sum over countries) changed over time? (years with >=100 reporting countries)
SELECT year_key AS year, COUNT(total_energy_twh) AS countries_reporting, ROUND(SUM(total_energy_twh)::numeric, 0) AS total_energy_twh
FROM fact_energy_gdp WHERE year_key >= 1965
GROUP BY year_key HAVING COUNT(total_energy_twh) >= 100 ORDER BY year_key;

-- name: Q3_gdp_energy_correlation
-- Is GDP per capita associated with energy use per capita? (Pearson r on natural logs, per year)
SELECT year_key AS year, COUNT(*) AS countries,
       ROUND(corr(LN(gdp_per_capita_usd), LN(total_energy_per_capita_kwh))::numeric, 3) AS r_log_log,
       ROUND(regr_slope(LN(total_energy_per_capita_kwh), LN(gdp_per_capita_usd))::numeric, 3) AS elasticity,
       ROUND(regr_r2(LN(total_energy_per_capita_kwh), LN(gdp_per_capita_usd))::numeric, 3) AS r_squared
FROM fact_energy_gdp
WHERE gdp_per_capita_usd > 0 AND total_energy_per_capita_kwh > 0 AND year_key IN (1990, 2000, 2010, 2022)
GROUP BY year_key ORDER BY year_key;

-- name: Q3b_scatter_2022
SELECT c.country_name, f.gdp_per_capita_usd, f.total_energy_per_capita_kwh
FROM fact_energy_gdp f JOIN dim_country c USING (country_key)
WHERE f.year_key = 2022 AND f.gdp_per_capita_usd > 0 AND f.total_energy_per_capita_kwh > 0;

-- name: Q4_growth_in_both
-- Which countries grew in BOTH GDP per capita and energy per capita between 2000 and 2022?
WITH a AS (SELECT country_key, gdp_per_capita_usd g0, total_energy_per_capita_kwh e0 FROM fact_energy_gdp WHERE year_key = 2000),
     b AS (SELECT country_key, gdp_per_capita_usd g1, total_energy_per_capita_kwh e1 FROM fact_energy_gdp WHERE year_key = 2022)
SELECT c.country_name, ROUND(g0) AS gdp_pc_2000, ROUND(g1) AS gdp_pc_2022, ROUND(100 * (g1 / g0 - 1), 0) AS gdp_growth_pct,
       ROUND(e0) AS kwh_pc_2000, ROUND(e1) AS kwh_pc_2022, ROUND(100 * (e1 / e0 - 1), 0) AS energy_growth_pct
FROM a JOIN b USING (country_key) JOIN dim_country c USING (country_key)
WHERE g0 > 0 AND e0 > 0 AND g1 > g0 AND e1 > e0
ORDER BY gdp_growth_pct DESC LIMIT 15;

-- name: Q4b_growth_summary
WITH a AS (SELECT country_key, gdp_per_capita_usd g0, total_energy_per_capita_kwh e0 FROM fact_energy_gdp WHERE year_key = 2000),
     b AS (SELECT country_key, gdp_per_capita_usd g1, total_energy_per_capita_kwh e1 FROM fact_energy_gdp WHERE year_key = 2022)
SELECT CASE WHEN g1 > g0 AND e1 > e0 THEN 'both grew' WHEN g1 > g0 THEN 'only GDP grew'
            WHEN e1 > e0 THEN 'only energy grew' ELSE 'neither grew' END AS pattern, COUNT(*) AS countries
FROM a JOIN b USING (country_key) WHERE g0 > 0 AND e0 > 0 GROUP BY 1 ORDER BY 2 DESC;

-- name: Q5_renewables_by_income_quartile
-- Does the renewable share of energy differ across GDP-per-capita quartiles (2022)?
WITH d AS (SELECT gdp_per_capita_usd g, renewables_share_pct r, NTILE(4) OVER (ORDER BY gdp_per_capita_usd) AS q
           FROM fact_energy_gdp WHERE year_key = 2022 AND gdp_per_capita_usd > 0 AND renewables_share_pct IS NOT NULL)
SELECT q AS gdp_quartile, COUNT(*) AS countries, ROUND(MIN(g)) AS min_gdp_pc, ROUND(MAX(g)) AS max_gdp_pc,
       ROUND(AVG(r)::numeric, 1) AS avg_renewables_pct, ROUND((percentile_cont(0.5) WITHIN GROUP (ORDER BY r))::numeric, 1) AS median_renewables_pct
FROM d GROUP BY q ORDER BY q;
