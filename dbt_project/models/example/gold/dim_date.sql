-------------------------------------------------------------
--- DBT Model: dim_date 
--- Description: This model generates a date dimension table
-------------------------------------------------------------
{{ config(materialized='table') }}
WITH bounds AS (
    SELECT
        MIN([transit_date]) AS min_date,
        MAX([transit_date]) AS max_date
    FROM {{ ref('silver_daily_chokepoints') }}
),

nums AS (
    SELECT TOP (
        SELECT DATEDIFF(DAY, min_date, max_date) + 1
        FROM bounds
    )
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
   FROM {{ ref('silver_daily_chokepoints') }}),

dates AS (
    SELECT
        DATEADD(DAY, n, (SELECT min_date FROM bounds)) AS full_date
    FROM nums
),

d AS (
    SELECT
        full_date,
        CASE DATENAME(WEEKDAY, full_date)
            WHEN 'Monday'    THEN 1
            WHEN 'Tuesday'   THEN 2
            WHEN 'Wednesday' THEN 3
            WHEN 'Thursday'  THEN 4
            WHEN 'Friday'    THEN 5
            WHEN 'Saturday'  THEN 6
            WHEN 'Sunday'    THEN 7
        END AS Day_Of_Week
    FROM dates
)

SELECT
    CAST(CONVERT(CHAR(8), full_date, 112) AS INT) AS date_key,
    CAST(full_date AS DATE) AS full_date,
    CAST(YEAR(full_date) AS SMALLINT) AS year,
    CAST(DATEPART(QUARTER, full_date) AS TINYINT) AS quarter,
    CAST(MONTH(full_date) AS TINYINT) AS month,
    CAST(DATEPART(ISO_WEEK, full_date) AS TINYINT) AS iso_week,
    CAST(DATEADD(DAY, -(Day_Of_Week - 1), full_date) AS DATE) AS week_start_date,
    CAST(DAY(full_date) AS TINYINT) AS day,
    CAST(Day_Of_Week AS TINYINT) AS day_of_week,
    CAST(CASE WHEN Day_Of_Week IN (6, 7) THEN 1 ELSE 0 END AS BIT) AS is_weekend
FROM d