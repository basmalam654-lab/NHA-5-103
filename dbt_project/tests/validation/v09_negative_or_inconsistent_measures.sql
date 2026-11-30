{{ config(tags=['validation']) }}
-- negative values or impossible relations in gold measures
select 'fact_daily_summary' as tbl, chokepoint_id, date_key, cast(null as int) as vessel_type_id
from {{ ref('fact_daily_summary') }}
where n_cargo < 0 or n_total < 0 or capacity_cargo < 0 or capacity_total < 0
   or n_cargo > n_total
   or capacity_cargo > capacity_total
union all
select 'fact_daily_transit', chokepoint_id, date_key, vessel_type_id
from {{ ref('fact_daily_transit') }}
where vessel_count < 0 or capacity < 0
