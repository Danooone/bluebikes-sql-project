
--8.1

--Самые популярные для старта
Select Top 10
    start_station_id,
    Count(*) as popular_start_station
From dbo.v_rides r
Where start_station_id IS NOT NULL
Group By start_station_id
Order By popular_start_station DESC

--Самые популярные для конца
Select Top 10
    end_station_id,
    Count(*) as popular_end_station
From dbo.v_rides r
Where end_station_id IS NOT NULL
Group By end_station_id
Order By popular_end_station DESC

-- средняя и медиана поездок по типу(ИИ)
Select Distinct
    rideable_type_name,
    Avg(duration_min) Over (Partition By rideable_type_name) as avg_min,
    Percentile_Cont(0.5) Within Group (Order By duration_min)
        Over (Partition By rideable_type_name) as median_min
From dbo.v_rides

--Поездки время и расстояние
Select
    user_type_name,
    Count(*)as rides,
    Avg(duration_min) as avg_duration_min,
    Avg(distance_km) as avg_distance_km
From dbo.v_rides
Group By user_type_name

--Процент использования
Select
    user_type_name,
    Round(Count(*) * 100.0 / (Select count(*) from dbo.v_rides),2)  as prc_user
From dbo.v_rides
Group By user_type_name

--Выходные и будни мембер и левый чел
Select
    user_type_name,
    week_day,
    Count(*) as rides
From dbo.v_rides
Group By user_type_name,week_day
Order By user_type_name,week_day

--Когда используется чаще всего
Select
    start_hour,
    SUM(case when day_name = 'Monday' Then 1 Else 0 End) as Monday,
    SUM(case when day_name = 'Tuesday' Then 1 Else 0 End) as Tuesday,
    SUM(case when day_name = 'Wednesday' Then 1 Else 0 End) as Wednesday,
    SUM(case when day_name = 'Thursday' Then 1 Else 0 End) as Thursday,
    SUM(case when day_name = 'Friday' Then 1 Else 0 End) as Friday,
    SUM(case when day_name = 'Saturday' Then 1 Else 0 End) as Saturday,
    SUM(case when day_name = 'Sunday' Then 1 Else 0 End) as Sunday
from dbo.v_rides
Group By start_hour
Order By start_hour DESC


--самые популярные станции
Select Top 10
    s.station_name,
    Count(*) as total
From (
    Select start_station_id as station_id From dbo.rides
    Union All
    Select end_station_id From dbo.rides
) x
Join dbo.stations s on s.station_id = x.station_id
Group By s.station_id, s.station_name
Order By total DESC

