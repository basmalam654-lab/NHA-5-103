{{ config(severity='warn', tags=['validation']) }}
-- fact_daily_summary totals must equal the sum of fact_daily_transit per chokepoint/day
with t as (
    select chokepoint_id, date_key,
           sum(vessel_count) as vessels,
           sum(capacity)     as cap
    from {{ ref('fact_daily_transit') }}
    group by chokepoint_id, date_key
)
select s.chokepoint_id, s.date_key,
       s.n_total as summary_n_total, t.vessels as transit_vessels,
       s.capacity_total as summary_capacity, t.cap as transit_capacity
from {{ ref('fact_daily_summary') }} s
left join t on t.chokepoint_id = s.chokepoint_id and t.date_key = s.date_key
where t.chokepoint_id is null
   or s.n_total <> t.vessels
   or abs(cast(isnull(s.capacity_total, 0) as float) - cast(isnull(t.cap, 0) as float)) > 1
