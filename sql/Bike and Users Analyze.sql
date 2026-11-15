use [250888]

--8.3

--Сколько на чем катаются
Select
    rideable_type_name,
    Count(*) as rides,
    Round(Count(*) * 100.0 / (Select count(*) from dbo.v_rides),2)  as prc_rideable
From dbo.v_rides
Group By rideable_type_name

--Проверка по расстоянию и времени поздки у членов и левых людей уже была в 8.1 поэтому тут сравним количество по времени
Select
    start_hour,
    Sum(Case When user_type_name = 'member' then 1 else 0 End) as member_ride,
    Sum(Case When user_type_name = 'casual' then 1 else 0 End) as casual_ride
From dbo.v_rides
Group By start_hour

--Инфа по использованию пользователям
Select
    user_type_name,
    Avg(duration_min) as avg_min,
    Min(duration_min) as min_min,
    Max(duration_min) as Max_min
From dbo.v_rides
Group By user_type_name

--Распределение по времени использования
Select
    user_type_name,
    Sum(Case When duration_min < 10 Then 1 Else 0 End) as under_10,
    Sum(Case When duration_min >= 10 And duration_min < 30 Then 1 Else 0 End) as from_10_to_30,
    Sum(Case When duration_min >= 30 And duration_min < 60 Then 1 Else 0 End) as from_30_to_60,
    Sum(Case When duration_min >= 60 Then 1 Else 0 End) as over_60
From dbo.v_rides
Group By user_type_name

--Медиана по времни среди пользователей
Select
    Distinct user_type_name,
    Percentile_Cont(0.5) Within Group (Order By duration_min)
        Over (Partition By user_type_name) as median_min
From dbo.v_rides

--Jaký je průměrný počet jízd na uživatele, pokud to dostupná data umožňují? -А никак нахуй данных нихуя нет, есть ток два типа еблана и нет ID