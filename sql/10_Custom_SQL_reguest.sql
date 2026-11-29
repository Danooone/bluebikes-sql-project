--Custom Request SQL

--At what times do people leave the station on weekdays: in the morning (7–9) or in the evening (16–18)? If we change DESC to ASC, the stations that empty out in the evening will appear at the top.
--In the morning, people go to work; in the evening, they come home from work.
Select Top 10
    s.station_name,
    Sum(Case When r.start_hour Between 7 And 9   Then 1 Else 0 End) as morning_departures,
    Sum(Case When r.start_hour Between 16 And 18 Then 1 Else 0 End) as evening_departures
From dbo.v_rides r
Join dbo.stations s on s.station_id = r.start_station_id
Where r.week_day = 'Weekdays'
Group By s.station_name
Order By Sum(Case When r.start_hour Between 7 And 9 Then 1 Else 0 End)- Sum(Case When r.start_hour Between 16 And 18 Then 1 Else 0 End) DESC

--Stations with the highest proportion of casual users
--Stations that are popular with tourists should be prioritized more on weekends and during tourist seasons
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