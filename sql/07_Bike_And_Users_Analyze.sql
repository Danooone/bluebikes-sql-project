--8.3

--How much do people ride, and what kinds of bikes do they ride
Select
    rideable_type_name,
    Count(*) as rides,
    Round(Count(*) * 100.0 / (Select count(*) from dbo.v_rides),2)  as prc_rideable
From dbo.v_rides
Group By rideable_type_name

--We already checked the distance and time differences for members and non-members in version 8.1, so here we'll compare the numbers based on time.
Select
    start_hour,
    Sum(Case When user_type_name = 'member' then 1 else 0 End) as member_ride,
    Sum(Case When user_type_name = 'casual' then 1 else 0 End) as casual_ride
From dbo.v_rides
Group By start_hour

--Information on User Usage
Select
    user_type_name,
    Avg(duration_min) as avg_min,
    Min(duration_min) as min_min,
    Max(duration_min) as Max_min
From dbo.v_rides
Group By user_type_name

--Breakdown by usage time
Select
    user_type_name,
    Sum(Case When duration_min < 10 Then 1 Else 0 End) as under_10,
    Sum(Case When duration_min >= 10 And duration_min < 30 Then 1 Else 0 End) as from_10_to_30,
    Sum(Case When duration_min >= 30 And duration_min < 60 Then 1 Else 0 End) as from_30_to_60,
    Sum(Case When duration_min >= 60 Then 1 Else 0 End) as over_60
From dbo.v_rides
Group By user_type_name

--Median time among users
Select
    Distinct user_type_name,
    Percentile_Cont(0.5) Within Group (Order By duration_min)
        Over (Partition By user_type_name) as median_min
From dbo.v_rides
