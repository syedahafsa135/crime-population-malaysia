WITH crime AS (
  SELECT state AS state_name,
         CAST(SUBSTR(CAST("date" AS VARCHAR), 1, 4) AS INTEGER) AS crime_year,
         SUM(CASE WHEN category = 'assault' THEN crimes ELSE 0 END) AS violent_crimes,
         SUM(CASE WHEN category = 'property' THEN crimes ELSE 0 END) AS property_crimes,
         SUM(crimes) AS total_crimes
  FROM crime_district
  WHERE state <> 'Malaysia' AND district = 'All' AND type = 'all'
  GROUP BY 1, 2
),
pop AS (
  SELECT CASE WHEN state = 'W.P. Putrajaya' THEN 'W.P. Kuala Lumpur'
              WHEN state = 'W.P. Labuan' THEN 'Sabah'
              ELSE state END AS state_name,
         CAST(SUBSTR(CAST("date" AS VARCHAR), 1, 4) AS INTEGER) AS pop_year,
         SUM(population) AS population_k
  FROM population_state
  WHERE sex = 'both' AND age = 'overall' AND ethnicity = 'overall'
  GROUP BY 1, 2
)
SELECT c.state_name, c.crime_year, p.population_k,
       c.violent_crimes, c.property_crimes, c.total_crimes,
       ROUND(c.total_crimes * 100.0 / p.population_k, 1) AS crimes_per_100k,
       ROUND(100.0 * c.property_crimes / c.total_crimes, 1) AS property_share_pct
FROM crime c
JOIN pop p ON c.state_name = p.state_name AND c.crime_year = p.pop_year
ORDER BY c.crime_year, c.state_name;
