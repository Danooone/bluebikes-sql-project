--v_rides representation: trips with derived attributes
--(duration, date ranges, weekdays/weekends, season, GPS distance)

 Create View dbo.v_rides as
     Select
        r.*,
        ut.user_type_name,
        rt.rideable_type_name,
        DATEDIFF(Second, r.ride_start,r.ride_end)/60.0 as duration_min,
        DatePart(Year, r.ride_start) as start_year,
        DatePart(Month, r.ride_start) as start_month,
        DatePart(Day, r.ride_start) as start_day,
        DatePart(Hour, r.ride_start) as start_hour,
        DateName(WeekDay , r.ride_start) as day_name,
        (Case
            When DateName(WeekDay, r.ride_start) = 'Saturday' or DateName(WeekDay, r.ride_start) = 'Sunday' Then 'Weekend'
            Else 'Weekdays'
        End) as week_day,
        (Case
            When DatePart(Month, r.ride_start) in (1,2,12) Then 'Winter'
            When DatePart(Month, r.ride_start) in (3,4,5) Then 'Spring'
            When DatePart(Month, r.ride_start) in (6,7,8) Then 'Summer'
            Else 'Autumn'
        End) as season,
        6371 * 2 * ASIN(SQRT(POWER(SIN(RADIANS(end_lat - start_lat) / 2), 2)+ COS(RADIANS(start_lat)) * COS(RADIANS(end_lat))* POWER(SIN(RADIANS(end_lng - start_lng) / 2), 2))) AS distance_km
    From dbo.rides r
Join dbo.user_type ut on ut.user_type_id = r.user_type_id
Join dbo.rideable_type rt on rt.rideable_type_id = r.rideable_type_id

