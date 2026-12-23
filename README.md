# Crime and Population in Malaysia

**Joins national crime and population data to compare crime risk between Malaysian states, using SQL, a visual ETL pipeline and a 10-graph dashboard.**

**Case study with interactive charts:** <https://syedahafsa135.github.io/projects/crime-population.html>

![Crimes per 100,000 people by state, 2023](images/charts/04-crime-rate-by-state.png)

## The question

Are the states with the most crimes also the states with the highest crime risk per person? Crime counts alone make states with few people look safer than they may be, so the crime data had to be joined with population data.

## Context

Master of Data Science coursework, Universiti Kebangsaan Malaysia (UKM), 2026.

## Key numbers

| | |
|---|---|
| Source rows | 289,215 (19,152 crime + 270,063 population) |
| Fall in crime, 2016 to 2023 | 53.3% |
| Highest crime rate in 2023 | Kuala Lumpur, 213.7 per 100,000 people |
| Transformations in the main ETL job | 10 |

## Data

- [Crimes by District and Crime Type](https://data.gov.my/data-catalogue/crime_district), Royal Malaysian Police
- [Population Table: States](https://data.gov.my/data-catalogue/population_state), Department of Statistics Malaysia

Both are from data.gov.my under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Pipeline

```
CSV files → Storage → Crawler and Data Catalog → SQL exploration → ETL → Parquet tables → Dashboard
```

The main ETL job:

1. Filter out total rows
2. Take the year from the date
3. Split violent and property crimes into columns
4. Match state names
5. Aggregate by state and year
6. Rename columns
7. Join on state and year
8. Calculate crimes per 100,000 people and the property crime share
9. Drop duplicate keys
10. Convert CSV to Parquet

![ETL job: preparing the crime data](images/etl/job1-prepare.png)

![ETL job: joining crime and population](images/etl/job1-join.png)

## Findings

| # | Chart | Finding |
|---|---|---|
| 1 | Total crimes, 2016–2023 | Crime fell 53.3%, from 112,355 in 2016 to 52,444 in 2023, with a small 3.2% rise in the last year. |
| 2 | Violent and property crimes by year | Property crime stayed at about 80% of all crimes, even as the total fell by half. |
| 3 | Total crimes by state, 2023 | Selangor recorded 13,739 crimes, 26.2% of the national total. |
| 4 | Crimes per 100,000 people by state, 2023 | Per person, Kuala Lumpur (213.7), Kedah (208.6) and Pulau Pinang (203.3) rank above Selangor (190.6). |
| 5 | Crime rate in four states, 2020–2023 | Kuala Lumpur's rate fell about 46% in three years, while Kedah's rose from 193.8 to 208.6. |
| 6 | Change in crime by state, 2016–2023 | Crime fell in every state, most in Kuala Lumpur (−73.3%) and least in Sabah (−23.3%). |
| 7 | Crimes by type, 2023 | Other theft, break-ins and motorcycle theft made up 72.4% of crimes. |
| 8 | Vehicle theft by type, 2016–2023 | Motorcycle theft fell 69.5% but is still about three times car theft. |
| 9 | Population and total crimes, 2023 | Population and crime are strongly related (correlation about 0.95), although Selangor influences this heavily. |
| 10 | Top 10 police districts, property crime 2023 | Five of the ten districts with the most property crime are in Selangor, led by Gombak (1,402). |

![Crime rate in four states, 2020 to 2023](images/charts/05-rate-trend-four-states.png)

![Change in crime by state, 2016 to 2023](images/charts/06-change-by-state.png)

All 10 charts are in [`images/charts/`](images/charts/).

## SQL

| File | What it does | Techniques |
|---|---|---|
| [`01_national_trend.sql`](sql/01_national_trend.sql) | Total crimes per year and the change on the year before | CTE, LAG window function |
| [`02_crime_rate_by_state_2023.sql`](sql/02_crime_rate_by_state_2023.sql) | Crimes per 100,000 people by state, ranked | CTEs, JOIN, CASE, RANK window function |
| [`03_change_by_state_2016_2023.sql`](sql/03_change_by_state_2016_2023.sql) | Change in crime by state, 2016 to 2023 | Conditional aggregation with CASE |
| [`04_crime_type_share_2023.sql`](sql/04_crime_type_share_2023.sql) | Share of each crime type, overall and within its category | SUM window function with PARTITION BY |
| [`05_top_districts_2023.sql`](sql/05_top_districts_2023.sql) | Top 10 districts for property crime | RANK, overall and within each state |
| [`06_etl_join_crime_population.sql`](sql/06_etl_join_crime_population.sql) | The ETL join written as SQL | CTEs, CASE, JOIN on two keys |

## Problems solved

- **Double counting.** Both files mix total rows with detail rows, so totals were filtered out first.
- **Different state lists.** The crime data includes Putrajaya under Kuala Lumpur and Labuan under Sabah, but the population data lists them separately. They were combined before the join.
- **Unreadable labels.** Long crime type names hid a line in a chart legend, so names were shortened in the ETL job.

## Limitations

- Unreported crimes are not included, and the crime data ends in 2023.
- Rates are compared only from 2020, because the population series jumps between 2019 and 2020. The `crimes_per_100k` column in `data/crime_population_state.csv` is filled for every year, but values before 2020 should not be compared with later ones.
- Kuala Lumpur's rate counts residents only, not commuters or visitors.
- The charts show patterns, not causes.

## My role

I did all of this project myself. I loaded the raw files into storage, catalogued them with a crawler and explored them in SQL. I built the ETL jobs that clean, join and convert the data, and I designed the 10-chart dashboard and wrote the findings.

## Tools

Analytics Lab Cloud (storage, data catalog, SQL editor, visual ETL, dashboards), SQL, Parquet.

## Folder structure

```
crime-population-malaysia/
├── README.md
├── data/       the four output tables as CSV
├── sql/        five analysis queries and the main ETL query
└── images/
    ├── charts/ the 10 dashboard charts, rebuilt for the case study
    └── etl/    screenshots of the ETL job
```

In the data, `assault` means violent crime, and Kuala Lumpur appears as `W.P. Kuala Lumpur`.

---

Author: Syeda Hafsa · [Portfolio](https://syedahafsa135.github.io/) · [LinkedIn](https://www.linkedin.com/in/syeda-hafsa-140324224)
