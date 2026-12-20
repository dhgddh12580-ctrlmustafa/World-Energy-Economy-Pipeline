INSERT INTO fact_energy_gdp AS f
    (country_key, year_key, population, total_energy_twh, total_energy_per_capita_kwh, electricity_demand_twh,
     fossil_share_pct, renewables_share_pct, low_carbon_share_pct, gdp_per_capita_usd, row_hash)
SELECT c.country_key, s.year, ROUND(s.population), s.total_energy_twh, s.total_energy_per_capita_kwh, s.electricity_demand_twh,
       s.fossil_share_pct, s.renewables_share_pct, s.low_carbon_share_pct, s.gdp_per_capita_usd, s.row_hash
FROM stg_fact s JOIN dim_country c ON c.iso3 = s.iso3
ON CONFLICT (country_key, year_key) DO UPDATE SET
    population = EXCLUDED.population, total_energy_twh = EXCLUDED.total_energy_twh,
    total_energy_per_capita_kwh = EXCLUDED.total_energy_per_capita_kwh, electricity_demand_twh = EXCLUDED.electricity_demand_twh,
    fossil_share_pct = EXCLUDED.fossil_share_pct, renewables_share_pct = EXCLUDED.renewables_share_pct,
    low_carbon_share_pct = EXCLUDED.low_carbon_share_pct, gdp_per_capita_usd = EXCLUDED.gdp_per_capita_usd,
    row_hash = EXCLUDED.row_hash, updated_at = now()
WHERE f.row_hash IS DISTINCT FROM EXCLUDED.row_hash;
