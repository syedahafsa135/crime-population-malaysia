SELECT state,
       SUM(CASE WHEN CAST("date" AS VARCHAR) LIKE '2016%' THEN crimes ELSE 0 END) AS crimes_2016,
       SUM(CASE WHEN CAST("date" AS VARCHAR) LIKE '2023%' THEN crimes ELSE 0 END) AS crimes_2023,
       ROUND(100.0 * (SUM(CASE WHEN CAST("date" AS VARCHAR) LIKE '2023%' THEN crimes ELSE 0 END)
                    - SUM(CASE WHEN CAST("date" AS VARCHAR) LIKE '2016%' THEN crimes ELSE 0 END))
             / SUM(CASE WHEN CAST("date" AS VARCHAR) LIKE '2016%' THEN crimes ELSE 0 END), 1) AS pct_change
FROM crime_district
WHERE state <> 'Malaysia' AND district = 'All' AND type = 'all'
GROUP BY state
ORDER BY pct_change;
