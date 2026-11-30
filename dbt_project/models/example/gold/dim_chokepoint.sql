{{ config(materialized='table') }}
SELECT 
TRY_CONVERT(SMALLINT , REPLACE(chokepoint_id ,'chokepoint' ,'')) AS chokepoint_id ,
   CAST(chokepoint_id AS VARCHAR(20)) AS chokepoint_code,
   CAST(chokepoint_name AS VARCHAR(60)) AS chokepoint_name,
   CAST(lat AS DECIMAL(9,6)) AS latitude,
   CAST(lon AS DECIMAL(9,6)) AS longitude

from {{ ref('silver_chokepoints') }}