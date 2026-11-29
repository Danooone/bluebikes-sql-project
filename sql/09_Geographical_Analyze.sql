--8.5

--Distances between the start and the end
Select
    Count(*) as rides,
    Avg(distance_km) as avg_km,
    Min(distance_km) as min_km,
    Max(distance_km) as max_km
From dbo.v_rides
Where distance_km > 0


--How do trips by bike differ
Select
    rideable_type_name,
    Count(*) as rides,
    Avg(distance_km) as avg_km,
    Min(distance_km) as min_km,
    Max(distance_km) as max_km
From dbo.v_rides
Where distance_km > 0
Group By rideable_type_name

--How do trips differ by user type
Select
    user_type_name,
    Count(*) as rides,
    Avg(distance_km) as avg_km,
    Min(distance_km) as min_km,
    Max(distance_km) as max_km
From dbo.v_rides
Where distance_km > 0
Group By user_type_name

--Trips with no coordinates 
Select
    Sum(Case When start_lat is null Or start_lng is null Then 1 Else 0 End) as no_start_gps,
    Sum(Case When end_lat is null Or end_lng is null Then 1 Else 0 End) as no_end_gps
From dbo.v_rides

--Coordinate anomalies
Select
    Min(start_lat) as min_start_lat, Max(start_lat) as max_start_lat,
    Min(start_lng) as min_start_lng, Max(start_lng) as max_start_lng,
    Min(end_lat) as min_end_lat,     Max(end_lat) as max_end_lat,
    Min(end_lng) as min_end_lng,     Max(end_lng) as max_end_lng
From dbo.v_rides

--GPS issues (speed too high for a bike)
Select
    Count(*) as very_fast
From dbo.v_rides
Where (distance_km / (duration_min / 60.0)) > 50