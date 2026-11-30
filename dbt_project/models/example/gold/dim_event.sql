{{ config(materialized='table') }}
SELECT 
   CAST(event_id AS BIGINT) AS event_id,
   CAST(event_type_name AS VARCHAR(50)) AS event_type_name,
   CAST(event_type AS VARCHAR(20)) AS event_type,
   CAST(event_name AS VARCHAR(150)) AS event_name,
   CAST(alert_level AS VARCHAR(50)) AS alert_level,
   CAST(countries AS VARCHAR(300)) AS country,
   CAST(start_at AS DATE) AS start_date,
   CAST(end_at AS DATE) AS end_date,
   CAST(severity_text AS VARCHAR(255)) AS severity_text,
   CAST(lat AS DECIMAL(9,6)) AS latitude,
   CAST(lon AS DECIMAL(9,6)) AS longitude
FROM {{ ref ('silver_disruptions') }}