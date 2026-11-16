

--8.5

--Растояния между стартом и концом
Select
    Count(*) as rides,
    Avg(distance_km) as avg_km,
    Min(distance_km) as min_km,
    Max(distance_km) as max_km
From dbo.v_rides
Where distance_km > 0


--Чем отличаются поездки по типу велика
Select
    rideable_type_name,
    Count(*) as rides,
    Avg(distance_km) as avg_km,
    Min(distance_km) as min_km,
    Max(distance_km) as max_km
From dbo.v_rides
Where distance_km > 0
Group By rideable_type_name

--Чем отличается по типу пользователя
Select
    user_type_name,
    Count(*) as rides,
    Avg(distance_km) as avg_km,
    Min(distance_km) as min_km,
    Max(distance_km) as max_km
From dbo.v_rides
Where distance_km > 0
Group By user_type_name

--Поездки без координат(спиздили велик скорее всего)
Select
    Sum(Case When start_lat is null Or start_lng is null Then 1 Else 0 End) as no_start_gps,
    Sum(Case When end_lat is null Or end_lng is null Then 1 Else 0 End) as no_end_gps
From dbo.v_rides

--Аномалии координат(отсутсвуют)
Select
    Min(start_lat) as min_start_lat, Max(start_lat) as max_start_lat,
    Min(start_lng) as min_start_lng, Max(start_lng) as max_start_lng,
    Min(end_lat) as min_end_lat,     Max(end_lat) as max_end_lat,
    Min(end_lng) as min_end_lng,     Max(end_lng) as max_end_lng
From dbo.v_rides

--Проблемы с GPS(слишком высокая скорость для велика)
Select
    Count(*) as very_fast
From dbo.v_rides
Where (distance_km / (duration_min / 60.0)) > 50