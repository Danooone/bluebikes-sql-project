
--8.2

--Подсчет поездок по месяцам
Select
    start_month,
    Count(*) as rides
From dbo.v_rides
Group By start_month

--Подсчет поездок по времени в течении одного дня
Select
    start_hour,
    Count(*) as rides
From dbo.v_rides
Group By start_hour

--Разница между кол-вом поездок в выходные и будни в течении года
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


--Разница между сезонами
Select
    season,
    Count(*) as rides,
    Round(Count(*) * 100.0 / (Select count(*) from dbo.v_rides),2)  as prc_user,
    Avg(duration_min) as avg_duration
From dbo.v_rides
Group By season

--В какое время чаще всего использовались
Select
    Cast(ride_start as date) as ride_date,
    start_hour,
    Count(*) as rides
From dbo.v_rides
Group By Cast(ride_start as date),start_hour
Order By rides DESC

