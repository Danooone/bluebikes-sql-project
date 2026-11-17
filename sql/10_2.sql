USE [250888];
GO

/* 2 - В какие дни недели и часы спрос наименее стабилен?
   Для каждого часа каждого дня недели считаем число поездок по каждой
   календарной дате, включая даты с нулевым спросом. Далее рассчитываем
   среднее, стандартное отклонение и коэффициент вариации (CV).
   Анализ ограничен полным 2024 годом. */
WITH calendar AS (
    SELECT CAST('20240101' AS date) AS ride_date
    UNION ALL
    SELECT DATEADD(DAY, 1, ride_date)
    FROM calendar
    WHERE ride_date < CAST('20241231' AS date)
), hours AS (
    SELECT 0 AS ride_hour
    UNION ALL
    SELECT ride_hour + 1 FROM hours WHERE ride_hour < 23
), daily_hourly AS (
    SELECT CAST(ride_start AS date) AS ride_date,
           DATEPART(HOUR, ride_start) AS ride_hour,
           COUNT(*) AS rides
    FROM dbo.v_rides
    WHERE ride_start >= '20240101' AND ride_start < '20250101'
      AND duration_min BETWEEN 1 AND 1440
    GROUP BY CAST(ride_start AS date), DATEPART(HOUR, ride_start)
), complete_grid AS (
    SELECT c.ride_date,
           h.ride_hour,
           (DATEDIFF(DAY, CAST('20240101' AS date), c.ride_date) % 7) + 1 AS weekday_iso,
           COALESCE(d.rides, 0) AS rides
    FROM calendar c
    CROSS JOIN hours h
    LEFT JOIN daily_hourly d
      ON d.ride_date = c.ride_date AND d.ride_hour = h.ride_hour
), variability AS (
    SELECT weekday_iso,
           ride_hour,
           COUNT(*) AS observed_days,
           AVG(CAST(rides AS float)) AS avg_rides,
           STDEV(CAST(rides AS float)) AS stddev_rides,
           MAX(rides) AS max_rides
    FROM complete_grid
    GROUP BY weekday_iso, ride_hour
)
SELECT weekday_iso, ride_hour, observed_days,
       CAST(avg_rides AS decimal(12,2)) AS avg_rides,
       CAST(stddev_rides AS decimal(12,2)) AS stddev_rides,
       max_rides,
       CAST(stddev_rides / NULLIF(avg_rides, 0) AS decimal(12,3)) AS coefficient_of_variation
FROM variability
WHERE avg_rides > 0
ORDER BY coefficient_of_variation DESC, avg_rides DESC
OPTION (MAXRECURSION 366);
GO