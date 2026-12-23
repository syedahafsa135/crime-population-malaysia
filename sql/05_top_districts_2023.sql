WITH ranked AS (
  SELECT state, district, crimes,
         RANK() OVER (ORDER BY crimes DESC) AS national_rank,
         RANK() OVER (PARTITION BY state ORDER BY crimes DESC) AS rank_in_state
  FROM crime_district
  WHERE CAST("date" AS VARCHAR) LIKE '2023%'
    AND category = 'property' AND type = 'all'
    AND state <> 'Malaysia' AND district <> 'All'
)
SELECT national_rank, district, state, crimes, rank_in_state
FROM ranked
WHERE national_rank <= 10
ORDER BY national_rank;
