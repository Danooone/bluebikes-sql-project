USE [250888];

--Если не нравится дб то активируем это и сносим нахуй все

Drop TABLE If EXISTS dbo.rideable_type;
Drop TABLE If EXISTS dbo.user_type;
Drop TABLE If EXISTS dbo.stations;
Drop TABLE If EXISTS dbo.rides;

--Создаем нашу дб(наконец то)

Create Table dbo.user_type
(
    user_type_id INT Primary Key,
    user_type_name Nvarchar(20) NOT NULL
);

Create Table dbo.rideable_type
(
    rideable_type_id INT Primary Key,
    rideable_type_name Nvarchar(20) NOT NULL
);

Create Table dbo.stations
(
    station_id Nvarchar(20) Primary key,
    station_name Nvarchar(150),
    station_lat Float,
    station_lng Float
);

Create Table dbo.rides
(
    ride_id Nvarchar(50) Primary Key,
    rideable_type_id INT NOT NULL,
    user_type_id INT NOT NULL,
    ride_start Datetime2 NOT NULL,
    ride_end Datetime2 NOT NULL,
    start_station_id Nvarchar(20),
    end_station_id Nvarchar(20),
    start_lat Float,
    start_lng Float,
    end_lat Float,
    end_lng Float,
    Foreign Key (rideable_type_id) References dbo.rideable_type(rideable_type_id),
    Foreign Key (user_type_id) References dbo.user_type(user_type_id),
    Foreign Key (start_station_id) References dbo.stations(station_id),
    Foreign Key (end_station_id) References dbo.stations(station_id)
)
--Импорт простой тут всего два значения можно и ручками
Insert Into dbo.user_type Values (1, 'member'),(2, 'casual')

Insert Into dbo.rideable_type Values ( 1, 'classic_bike'), (2, 'electric_bike')

--А тут надо поебаться, тут каталог из станций делаю ( С ИИ )

Select Distinct start_station_name as station_name, UPPER(start_station_id) as station_Id
Into dbo.tempr_station_name
From dbo.stg_trips
Where start_station_id <> '' And start_station_name  <> '';
Insert Into dbo.stations (station_id, station_name, station_lat, station_lng)

Select UPPER(start_station_id),
    MAX(start_station_name),
       AVG(TRY_Cast(start_lat as Float)),
       AVG(TRY_Cast(start_lng as Float))
From dbo.stg_trips
Where start_station_id <> '' and start_station_name <> ''
Group By UPPER(start_station_id)

-- тут заполнения поездок

WITH travel_time as (
    Select *,
    DATEDIFF(Second, started_at, ended_at) as duration_sec,
    ROW_NUMBER() over (Partition By ride_id Order By Len(started_at)DESC ) as rn
    From dbo.stg_trips
)
Insert Into dbo.rides
Select
    t.ride_id,
    rts.rideable_type_id,
    ut.user_type_id,
    t.started_at,
    t.ended_at,
    UPPER(NULLIF(t.start_station_id, '')),
    COALESCE(UPPER(NULLIF(t.end_station_id, '')), stn.station_Id),
TRY_CAST(t.start_lat as Float),
TRY_CAST(t.start_lng as Float),
TRY_CAST(t.end_lat as Float),
TRY_CAST(t.end_lng AS FLOAT)
From travel_time t

Join dbo.rideable_type rts on rts.rideable_type_name = t.rideable_type
Join dbo.user_type ut on ut.user_type_name = t.member_casual
Left Join dbo.tempr_station_name stn on stn.station_name = t.end_station_name

Where t.rn = 1 And t.duration_sec >= 60 And t.duration_sec <= 86400

DROP TABLE dbo.tempr_station_name;