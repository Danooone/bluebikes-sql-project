
Select LEFT(started_at, 7) as Month,
       Count(*) as rides From dbo.stg_trips
Group By LEFT(started_at, 7)
Order By Month

--Check which fields contain empty entries

Select
    SUM(CASE When ride_id IS NULL OR ride_id = '' Then  1 Else  0 END) as no_ride_id,
    SUM(CASE When rideable_type IS NULL OR rideable_type = '' Then  1 Else  0 END) as no_bike_type,
    SUM(CASE When member_casual IS NULL OR member_casual= '' Then  1 Else  0 END) as no_user_type,
    SUM(CASE When started_at IS NULL OR started_at = '' Then  1 Else  0 END) as no_started,
    SUM(CASE When ended_at IS NULL OR ended_at = '' Then  1 Else  0 END) as no_ended,
    SUM(CASE When start_station_name IS NULL OR start_station_name = '' Then  1 Else  0 END) as no_start_name,
    SUM(CASE When start_station_id IS NULL OR start_station_id = '' Then  1 Else  0 END) as no_start_id,
    SUM(CASE When end_station_name IS NULL OR end_station_name = '' Then  1 Else  0 END) as no_end_name,
    SUM(CASE When end_station_id IS NULL OR end_station_id = '' Then  1 Else  0 END) as no_end_id,
    SUM(CASE When start_lat IS NULL OR start_lat = '' Then  1 Else  0 END) as no_start_lat,
    SUM(CASE When start_lng IS NULL OR start_lng= '' Then  1 Else  0 END) as no_start_lng,
    SUM(CASE When end_lat IS NULL OR end_lat= '' Then  1 Else  0 END) as no_end_lat,
    SUM(CASE When end_lng IS NULL OR end_lng = '' Then  1 Else  0 END) as no_end_lng
From dbo.stg_trips;


--Resolving Issues with Blank Fields in Station Names

Select Count(*) From dbo.stg_trips
Where end_station_name IS NOT NULL And end_station_id is null

--Check whether one ID corresponds to one station

WITH pairs as (
    Select start_station_name,
           start_station_id
    From dbo.stg_trips
    Where start_station_name IS NOT NULL And start_station_name <> ''
      And start_station_id   IS NOT NULL And start_station_id   <> ''
    UNION
    Select end_station_name,
           end_station_id
    From dbo.stg_trips
    Where end_station_name IS NOT NULL And end_station_name <> ''
      And end_station_id   IS NOT NULL And end_station_id   <> ''
)

Select Start_station_name,
       COUNT(Distinct start_station_id) as id_count,
       MIN(Start_station_id) as id_min,
       MAX(Start_station_id) as id_max
From pairs
Group By start_station_name
HAVING COUNT(Distinct start_station_id) > 1
Order By id_count DESC, start_station_name;

--Find out if it's possible to retrieve the station name based on its ID

WITH station as (
    Select start_station_name as name, MIN(start_station_id) as id
    From dbo.stg_trips
    Where start_station_name <> '' And start_station_id <> ''
    Group By start_station_name
)
Select COUNT(*) as rows_without_id,
       SUM(CASE When st.id IS NOT NULL Then  1 Else  0 END) as found_Id
From dbo.stg_trips s
LEFT JOIN station st ON st.name = s.end_station_name
Where s.end_station_name <> ''
  And(s.end_station_id IS NULL OR s.end_station_id = '');

--Type of transportation where passengers get off (at stations or not)

Select rideable_type,
       COUNT(*) as all_rides,
       SUM(CASE When start_station_id IS NULL OR start_station_id = '' Then  1 Else  0 END) as no_start_station,
       SUM(CASE When end_station_id IS NULL OR end_station_id= '' Then  1 Else  0 END) as no_end_station
From dbo.stg_trips
Group By rideable_type;


--Sorting Trips by Time

WITH travel_time as (
    Select *,DATEDIFF(Second, started_at, ended_at) as duration_sec From dbo.stg_trips
)

Select
    CASE
        When duration_sec < 0 Then  '0.negative'
        When duration_sec < 60 Then  '1.under 1 minute'
        When duration_sec < 300 Then  '2.1-5 minute'
        When duration_sec < 1800 Then  '3.5-30 minute'
        When duration_sec < 36000 Then  '4.30-60 minute'
        When duration_sec < 86400 Then  '5.1-24 hours'
        Else  '6.over 24 hours'
    END as time_long,
    Count(*) as ride
From travel_time
    Group By CASE
        When duration_sec < 0 Then  '0.negative'
        When duration_sec < 60 Then  '1.under 1 minute'
        When duration_sec < 300 Then  '2.1-5 minute'
        When duration_sec < 1800 Then  '3.5-30 minute'
        When duration_sec < 36000 Then  '4.30-60 minute'
        When duration_sec < 86400 Then  '5.1-24 hours'
        Else  '6.over 24 hours'
    END
Order By time_long

--Searching for anomalies in coordinates

Select MIN(start_lat) as min_lat, MAX(start_lat) as max_lat,
       MIN(start_lng) as min_lng, MAX(start_lng) as max_lng
From dbo.stg_trips;

Select MIN(end_lat) as min_lat, MAX(end_lat) as max_lat,
       MIN(end_lng) as min_lng, MAX(end_lng) as max_lng
From dbo.stg_trips;

--Filter criteria and calculating how many rows will be deleted

WITH travel_time as (
    Select *,
    DATEDIFF(Second, started_at, ended_at) as duration_sec,
    ROW_NUMBER() over (Partition By ride_id Order By Len(started_at)DESC ) as rn
    From dbo.stg_trips
)
SELECT
    SUM(CASE When rn > 1 Then  1 Else  0 END) as duplicates,
    SUM(CASE When duration_sec < 0 Then  1 Else  0 END) as negative,
    SUM(CASE When duration_sec Between 0 And 59 Then  1 Else  0 END) as under_1_min,
    SUM(CASE When duration_sec > 86400 Then  1 Else  0 END) as over_24h,
    SUM(CASE When rn > 1 or duration_sec < 60 or duration_sec > 86400 Then  1 Else  0 END) as Total
FROM travel_time;

