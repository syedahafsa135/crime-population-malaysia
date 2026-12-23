WITH crime AS (
  SELECT state, SUM(crimes) AS total_crimes
  FROM crime_district
  WHERE CAST("date" AS VARCHAR) LIKE '2023%'
    AND state <> 'Malaysia' AND district = 'All' AND type = 'all'
  GROUP BY state
),
pop AS (
  SELECT CASE WHEN state = 'W.P. Putrajaya' THEN 'W.P. Kuala Lumpur'
              WHEN state = 'W.P. Labuan' THEN 'Sabah'
              ELSE state END AS state,
         SUM(population) AS population_k
  FROM population_state
  WHERE CAST("date" AS VARCHAR) LIKE '2023%'
    AND sex = 'both' AND age = 'overall' AND ethnicity = 'overall'
  GROUP BY 1
)
SELECT c.state, c.total_crimes, ROUND(p.population_k, 1) AS population_k,
       ROUND(c.total_crimes * 100.0 / p.population_k, 1) AS crimes_per_100k,
       RANK() OVER (ORDER BY c.total_crimes / p.population_k DESC) AS rate_rank
FROM crime c
JOIN pop p ON c.state = p.state
ORDER BY rate_rank;
