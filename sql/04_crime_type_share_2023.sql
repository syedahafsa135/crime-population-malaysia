SELECT category, type, SUM(crimes) AS crimes,
       ROUND(100.0 * SUM(crimes) / SUM(SUM(crimes)) OVER (), 1) AS pct_of_all,
       ROUND(100.0 * SUM(crimes) / SUM(SUM(crimes)) OVER (PARTITION BY category), 1) AS pct_of_category
FROM crime_district
WHERE state = 'Malaysia' AND type <> 'all'
  AND CAST("date" AS VARCHAR) LIKE '2023%'
GROUP BY category, type
ORDER BY crimes DESC;
