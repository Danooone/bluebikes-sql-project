USE [250888]

--8.4

--View модель для большей оптимизации при поиске балланса станций
Create View dbo.v_station_balance as
With departures as (
    Select
        start_station_id as station_id,
        Count(*) as departures
    From dbo.rides
    Where start_station_id is not null
    Group By start_station_id
),
arrivals as (
    Select
        end_station_id as station_id,
        Count(*) as arrivals
    From dbo.rides
    Where end_station_id is not null
    Group By end_station_id
)
Select
    s.station_id,
    s.station_name,
    IsNull(d.departures, 0) as departures,
    IsNull(a.arrivals, 0) as arrivals,
    IsNull(a.arrivals, 0) - IsNull(d.departures, 0) as balance
From dbo.stations s
Left Join departures d on d.station_id = s.station_id
Left Join arrivals a   on a.station_id = s.station_id


--Станции где старт и финиш не совпадают
Select
    station_name,
    departures,
    arrivals,
    balance,
    balance * 100.0 / (departures + arrivals) as balance_pct
From dbo.v_station_balance
Where departures + arrivals >= 1000 And (departures > arrivals * 1.2 Or arrivals > departures * 1.2)
Order By balance_pct

--Наибольший избыток
Select Top 10
    station_name,
    departures,
    arrivals,
    balance
From dbo.v_station_balance
Order By balance DESC

--Станции которые пустеют
Select Top 10
    station_name,
    departures,
    arrivals,
    balance
From dbo.v_station_balance
Order By balance

--Самые популярные маршруты
Select Top 10
    s1.station_name as start_station,
    s2.station_name as end_station,
    Count(*) as rides
From dbo.rides r
Join dbo.stations s1 on s1.station_id = r.start_station_id
Join dbo.stations s2 on s2.station_id = r.end_station_id
Where r.start_station_id <> r.end_station_id
Group By s1.station_name, s2.station_name
Order By rides DESC

--Самые популярные маршруты по  типу(ниже все они)
Select Top 5
    s1.station_name as start_station,
    s2.station_name as end_station,
    Count(*) as rides
From dbo.v_rides r
Join dbo.stations s1 on s1.station_id = r.start_station_id
Join dbo.stations s2 on s2.station_id = r.end_station_id
Where r.user_type_name = 'member'
Group By s1.station_name, s2.station_name
Order By rides DESC

Select Top 5
    s1.station_name as start_station,
    s2.station_name as end_station,
    Count(*) as rides
From dbo.v_rides r
Join dbo.stations s1 on s1.station_id = r.start_station_id
Join dbo.stations s2 on s2.station_id = r.end_station_id
Where r.user_type_name = 'casual'
Group By s1.station_name, s2.station_name
Order By rides DESC

Select Top 5
    s1.station_name as start_station,
    s2.station_name as end_station,
    Count(*) as rides
From dbo.v_rides r
Join dbo.stations s1 on s1.station_id = r.start_station_id
Join dbo.stations s2 on s2.station_id = r.end_station_id
Where r.rideable_type_name = 'electric_bike'
Group By s1.station_name, s2.station_name
Order By rides DESC

Select Top 5
    s1.station_name as start_station,
    s2.station_name as end_station,
    Count(*) as rides
From dbo.v_rides r
Join dbo.stations s1 on s1.station_id = r.start_station_id
Join dbo.stations s2 on s2.station_id = r.end_station_id
Where r.rideable_type_name = 'classic_bike'
Group By s1.station_name, s2.station_name
Order By rides DESC

