{{ config(materialized='table') }}
SELECT DISTINCT
  p.event_id,
  c.chokepoint_id
FROM {{ ref('silver_disruption_ports')}} p
JOIN {{ref('dim_chokepoint')}} c
ON c.chokepoint_code = p.port_id