--Preparing for Analytics in Power BI

--Daily Analytics (Trends Over Time, Comparison of Types)
Create View dbo.v_pbi_daily as
Select
    Cast(ride_start as date) as ride_date,
    start_month,
    season,
    week_day,
    user_type_name,
    rideable_type_name,
    Count(*) as rides,
    Avg(duration_min) as avg_duration_min,
    Avg(distance_km) as avg_distance_km
From dbo.v_rides
Group By Cast(ride_start as date), start_month, season, week_day,user_type_name, rideable_type_name

--Hourly Analytics (Workload Throughout the Day)
Create View dbo.v_pbi_hourly as
Select start_hour,
       day_name,
       week_day,
       user_type_name,
       Count(*) as rides
From dbo.v_rides
Group By start_hour, day_name, week_day, user_type_name

--Station Analytics (Map and Balance)
Create View dbo.v_pbi_stations as
Select b.station_name,
       b.departures,
       b.arrivals,
       b.balance,
       b.departures + b.arrivals as total,
       s.station_lat,
       s.station_lng
From dbo.v_station_balance b
Join dbo.stations s on s.station_id = b.station_id


--Аналитика маршрутов(самые популярные)
Create View dbo.v_pbi_routes as
Select s1.station_name as start_station,
       s2.station_name as end_station,
       r.user_type_name,
       Count(*) as rides
From dbo.v_rides r
Join dbo.stations s1 on s1.station_id = r.start_station_id
Join dbo.stations s2 on s2.station_id = r.end_station_id
Group By s1.station_name, s2.station_name, r.user_type_name
Having Count(*) >= 500


