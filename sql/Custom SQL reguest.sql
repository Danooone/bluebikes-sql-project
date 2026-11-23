
--Custom Request SQL

--В какие часы со станции уезжают в будни: утром (7-9) или вечером (16-18), DESC меняем на ASC и сверху окажутся станции, которые пустеют вечером
--Утром едут на работу, вечером с нее
Select Top 10
    s.station_name,
    Sum(Case When r.start_hour Between 7 And 9   Then 1 Else 0 End) as morning_departures,
    Sum(Case When r.start_hour Between 16 And 18 Then 1 Else 0 End) as evening_departures
From dbo.v_rides r
Join dbo.stations s on s.station_id = r.start_station_id
Where r.week_day = 'Weekdays'
Group By s.station_name
Order By Sum(Case When r.start_hour Between 7 And 9 Then 1 Else 0 End)- Sum(Case When r.start_hour Between 16 And 18 Then 1 Else 0 End) DESC

--Станции старта с наибольшей долей случайных пользователей
--Станции которые популярны у туристов стоит ставить больше на выходные и туристические сезоны
Select Top 15
    s.station_name,
    Count(*) as rides,
    Sum(Case When r.user_type_name = 'casual' Then 1 Else 0 End) as casual_rides,
    Sum(Case When r.user_type_name = 'casual' Then 1 Else 0 End) * 100.0 / Count(*) as casual_pct
From dbo.v_rides r
Join dbo.stations s on s.station_id = r.start_station_id
Group By s.station_name
Having Count(*) >= 2000
Order By casual_pct DESC