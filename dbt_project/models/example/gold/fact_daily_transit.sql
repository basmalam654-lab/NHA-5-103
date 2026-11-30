{{ config(materialized='table') }}
SELECT
    c.chokepoint_id,
    d.date_key,
    v.vessel_type_id,
    CAST(A.vessel_count AS INT) AS vessel_count,
    CAST(A.capacity AS BIGINT) AS capacity

FROM {{ ref('silver_daily_chokepoints') }} s

JOIN {{ ref('dim_chokepoint') }} c
    ON c.chokepoint_code = s.chokepoint_id
JOIN {{ ref('dim_date')}} d
   ON d.full_date = CAST(s.transit_date AS DATE)

CROSS APPLY (VALUES
    ('container',      s.n_container,      s.capacity_container),
    ('dry_bulk',       s.n_dry_bulk,       s.capacity_dry_bulk),
    ('general_cargo',  s.n_general_cargo,  s.capacity_general_cargo),
    ('roro',           s.n_roro,           s.capacity_roro),
    ('tanker',         s.n_tanker,         s.capacity_tanker)
) AS A(type_code, vessel_count, capacity)

JOIN {{ ref('dim_vessel_type') }} v
    ON v.type_code = A.type_code
