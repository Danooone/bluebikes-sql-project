<div align="center">

# 🚲 Blue Bikes 2024: Bike-Sharing Analysis in SQL

When, where and who rides Boston's shared bikes, and what it means for the operator.

![SQL Server](https://img.shields.io/badge/SQL%20Server-2017-CC2927?logo=microsoftsqlserver&logoColor=white)
![T-SQL](https://img.shields.io/badge/T--SQL-analysis-336791)
![Power BI](https://img.shields.io/badge/Power%20BI-dashboard-F2C811?logo=powerbi&logoColor=black)
![Rides](https://img.shields.io/badge/rides-4.7M-2E86C1)

</div>

---

## About

A semester project (Brno University of Technology) analysing **all 4.7 million trips** of Boston's [Blue Bikes](https://bluebikes.com/system-data) bike-sharing system in 2024.

The goal is not just to count rides, but to answer the operator's questions:

- **When** is the system under the most pressure?
- **Where** do stations run empty or fill up?
- **How do** members and casual riders differ?
- **Which stations and routes** matter most to the network?
- **What** should change in capacity and bike rebalancing?

## What it does

```mermaid
flowchart LR
    A["📄 12 CSV files<br/>4.75M records"] --> B["🧹 Data quality<br/>duplicates, bad timestamps,<br/>missing stations"]
    B --> C["🧩 Data model<br/>4 tables, foreign keys"]
    C --> D["🔎 SQL analysis<br/>time, stations, routes,<br/>users, GPS"]
    D --> E["📊 Dashboard<br/>Power BI"]
    E --> F["💡 Recommendations<br/>for the operator"]
```

| Step | Result |
| --- | --- |
| **Import** | 12 monthly CSVs merged into one staging table, row counts verified |
| **Data quality** | 21,324 invalid records removed (0.45%), 403 missing station IDs recovered |
| **Data model** | normalised model: rides + lookup tables for stations, bike types and user types |
| **Derived attributes** | ride duration, time of day, weekday/weekend, season, GPS distance |
| **Analysis** | queries using `JOIN`, `CASE`, `HAVING`, CTEs and window functions |
| **Visualisation** | 5 charts and a summary dashboard in Power BI, including a station map |

## Key findings

| | Finding |
| --- | --- |
| 🚇 | **Bikes are mostly used for commuting.** Members make 71.3% of rides; weekdays peak at 8 AM and 5 PM. |
| 🏛 | **Cambridge is the core of the network.** 7 of the 10 busiest stations are around MIT, Harvard and Massachusetts Ave. |
| ☀️ | **Strong seasonality.** Most rides in September (582K); winter months see 2.7× fewer rides than summer. |
| 🔄 | **The imbalance is daily, not yearly.** Residential stations empty in the morning, campus and office stations in the evening. |
| 🏖 | **Tourists ride differently.** Along the waterfront and beaches, casual riders make up to 60% of rides. |

## Data model

```mermaid
erDiagram
    user_type ||--o{ rides : ""
    rideable_type ||--o{ rides : ""
    stations |o--o{ rides : "start / end"

    rides {
        nvarchar ride_id PK
        int rideable_type_id FK
        int user_type_id FK
        datetime2 ride_start
        datetime2 ride_end
        nvarchar start_station_id FK
        nvarchar end_station_id FK
        float start_lat
        float start_lng
        float end_lat
        float end_lng
    }
    stations {
        nvarchar station_id PK
        nvarchar station_name
    }
    user_type {
        int user_type_id PK
        nvarchar user_type_name
    }
    rideable_type {
        int rideable_type_id PK
        nvarchar rideable_type_name
    }
```

## Repository contents

| File | Purpose |
| --- | --- |
| `sql/01_import_data.sql` | merge 12 monthly tables into one staging table |
| `sql/02_data_quality.sql` | data quality checks: duplicates, missing values, ride duration, stations |
| `sql/03_create_database_model.sql` | create the normalised model and load the cleaned data |
| `sql/04_derived_attributes.sql` | `v_rides` view: duration, date parts, weekday/weekend, season, distance |
| `sql/05_Service_efficiency.sql` | busiest stations, average and median ride duration, peak hours |
| `sql/06_Time_And_Season_Analyze.sql` | rides by month and hour, weekdays vs weekends, seasons |
| `sql/07_Bike_And_Users_Analyze.sql` | bike types and member vs casual behaviour |
| `sql/08_Station_And_Trips_Analyze.sql` | station balance (arrivals vs departures), most frequent routes |
| `sql/09_Geographical_Analyze.sql` | GPS distance by bike and user type, geographic anomalies |
| `sql/10_Custom_SQL_reguest.sql` | custom questions: when stations run empty, where tourists ride |
| `sql/PowerBI view Models.sql` | aggregated views used by the Power BI dashboard |
| `docs/` | final report, ER diagram, dashboard screenshot |

> [!NOTE]
> Raw data (~1 GB) is not included. Download it from [bluebikes.com/system-data](https://bluebikes.com/system-data) and run the scripts in order `01` → `10`, then the Power BI views.

**Tech stack:** MS SQL Server 2017 · T-SQL · DataGrip / SSMS · Power BI Desktop
