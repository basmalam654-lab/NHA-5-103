{{ config(materialized='table') }}

SELECT 
   c.chokepoint_id,
   d.date_key,
   CAST(s.n_cargo AS INT) as n_cargo,
   CAST(s.n_total AS INT) AS n_total,
   CAST(s.capacity_cargo AS BIGINT) AS capacity_cargo,
   CAST(s.capacity AS BIGINT) AS capacity_total

   FROM {{ ref('silver_daily_chokepoints')}} s
   JOIN {{ ref('dim_chokepoint') }} c
   ON c.chokepoint_code = s.chokepoint_id
   JOIN {{ ref('dim_date')}} d
   ON d.full_date = CAST(s.transit_date AS DATE)