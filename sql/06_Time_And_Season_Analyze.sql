--8.2

--Monthly Trip Count
Select
    start_month,
    Count(*) as rides
From dbo.v_rides
Group By start_month

--Counting Trips by Time Over the Course of a Day
Select
    start_hour,
    Count(*) as rides
From dbo.v_rides
Group By start_hour

--The difference between the number of trips on weekends and weekdays throughout the year
Select
    week_day,
    start_month,
    Count(*) as rides,
    Count(Distinct Cast(ride_start as date)) as days,
    Count(*) / Count(Distinct Cast(ride_start as date)) as rides_per_day,
    Avg(duration_min) as avg_duration_min
From dbo.v_rides
Group By week_day,start_month
Order By start_month


--The Difference Between the Seasons
Select
    season,
    Count(*) as rides,
    Round(Count(*) * 100.0 / (Select count(*) from dbo.v_rides),2)  as prc_user,
    Avg(duration_min) as avg_duration
From dbo.v_rides
Group By season

--At what time were bicycles used most often
Select
    Cast(ride_start as date) as ride_date,
    start_hour,
    Count(*) as rides
From dbo.v_rides
Group By Cast(ride_start as date),start_hour
Order By rides DESC

