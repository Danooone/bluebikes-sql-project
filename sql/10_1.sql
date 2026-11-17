USE [250888];
GO

/* 1 - доля круговых поездок(с возвратом на первую станцию) у постоянников и гостей
   Для сопоставимости используем очищенные уникальные поездки из staging: одна запись на ride_id, длительность от 1 минуты до 24 часов. */
WITH deduplicated AS (
    SELECT s.*,
           ROW_NUMBER() OVER (
               PARTITION BY s.ride_id
               ORDER BY LEN(CONVERT(varchar(50), s.started_at)) DESC,
                        CONVERT(varchar(50), s.started_at) DESC
           ) AS rn
    FROM dbo.stg_trips AS s
    WHERE s.ride_id IS NOT NULL AND s.ride_id <> ''
), eligible AS (
    SELECT member_casual, start_station_id, end_station_id
    FROM deduplicated
    WHERE rn = 1
      AND TRY_CONVERT(datetime2, started_at) IS NOT NULL
      AND TRY_CONVERT(datetime2, ended_at) IS NOT NULL
      AND DATEDIFF(SECOND, TRY_CONVERT(datetime2, started_at),
                            TRY_CONVERT(datetime2, ended_at)) BETWEEN 60 AND 86400
      AND start_station_id IS NOT NULL AND start_station_id <> ''
      AND end_station_id IS NOT NULL AND end_station_id <> ''
      AND member_casual IN ('member', 'casual')
)
SELECT member_casual AS user_type,
       COUNT(*) AS rides_with_both_stations,
       SUM(CASE WHEN start_station_id = end_station_id THEN 1 ELSE 0 END) AS round_trips,
       CAST(100.0 * SUM(CASE WHEN start_station_id = end_station_id THEN 1 ELSE 0 END)
            / NULLIF(COUNT(*), 0) AS decimal(6,2)) AS round_trip_pct
FROM eligible
GROUP BY member_casual
ORDER BY round_trip_pct DESC;
GO
