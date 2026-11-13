SELECT 'stg_trips_01' AS tbl, COUNT(*) AS cnt, MIN(started_at) AS mn, MAX(started_at) AS mx FROM dbo.stg_trips_01 UNION ALL
SELECT 'stg_trips_02', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_02 UNION ALL
SELECT 'stg_trips_03', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_03 UNION ALL
SELECT 'stg_trips_04', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_04 UNION ALL
SELECT 'stg_trips_05', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_05 UNION ALL
SELECT 'stg_trips_06', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_06 UNION ALL
SELECT 'stg_trips_07', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_07 UNION ALL
SELECT 'stg_trips_08', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_08 UNION ALL
SELECT 'stg_trips_09', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_09 UNION ALL
SELECT 'stg_trips_10', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_10 UNION ALL
SELECT 'stg_trips_11', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_11 UNION ALL
SELECT 'stg_trips_12', COUNT(*), MIN(started_at), MAX(started_at) FROM dbo.stg_trips_12;

/* Checking Monthly Tables: Number of Rows and Date Range */

DROP TABLE IF EXISTS dbo.stg_trips;

SELECT * INTO dbo.stg_trips FROM (
    SELECT * FROM dbo.stg_trips_01 UNION ALL
    SELECT * FROM dbo.stg_trips_02 UNION ALL
    SELECT * FROM dbo.stg_trips_03 UNION ALL
    SELECT * FROM dbo.stg_trips_04 UNION ALL
    SELECT * FROM dbo.stg_trips_05 UNION ALL
    SELECT * FROM dbo.stg_trips_06 UNION ALL
    SELECT * FROM dbo.stg_trips_07 UNION ALL
    SELECT * FROM dbo.stg_trips_08 UNION ALL
    SELECT * FROM dbo.stg_trips_09 UNION ALL
    SELECT * FROM dbo.stg_trips_10 UNION ALL
    SELECT * FROM dbo.stg_trips_11 UNION ALL
    SELECT * FROM dbo.stg_trips_12
) AS t;

/* Combining 12 monthly tables into a single staging table.
   Use UNION ALL (not UNION) to avoid losing rows and wasting time
   searching for duplicates */

DROP TABLE IF EXISTS dbo.stg_trips_01, dbo.stg_trips_02, dbo.stg_trips_03,
                     dbo.stg_trips_04, dbo.stg_trips_05, dbo.stg_trips_06,
                     dbo.stg_trips_07, dbo.stg_trips_08, dbo.stg_trips_09,
                     dbo.stg_trips_10, dbo.stg_trips_11, dbo.stg_trips_12;
/* Deleting monthly tables. After that, all raw data is stored in dbo.stg_trips. */

SELECT TOP 10 s.*
FROM dbo.stg_trips s
JOIN (SELECT ride_id FROM dbo.stg_trips GROUP BY ride_id HAVING COUNT(*) > 1) d
  ON d.ride_id = s.ride_id
ORDER BY s.ride_id, s.started_at;

/*It was found that the total number of lines differed from the number of unique lines by 141. It turned out that the problem was related to the time (fractions of a second) at which two identical trips were recorded one after the other*/

