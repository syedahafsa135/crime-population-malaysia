WITH yearly AS (
  SELECT CAST(SUBSTR(CAST("date" AS VARCHAR), 1, 4) AS INTEGER) AS yr,
         SUM(crimes) AS total_crimes
  FROM crime_district
  WHERE state <> 'Malaysia' AND district = 'All' AND type = 'all'
  GROUP BY 1
)
SELECT yr, total_crimes,
       total_crimes - LAG(total_crimes) OVER (ORDER BY yr) AS yoy_change,
       ROUND(100.0 * (total_crimes - LAG(total_crimes) OVER (ORDER BY yr))
             / LAG(total_crimes) OVER (ORDER BY yr), 1) AS yoy_pct
FROM yearly
ORDER BY yr;
