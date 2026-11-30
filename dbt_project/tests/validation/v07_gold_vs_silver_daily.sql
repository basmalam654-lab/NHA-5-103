{{ config(severity='warn', tags=['validation']) }}
-- every silver daily row must appear in gold with the same numbers
with g as (
    select chokepoint_id as gold_cp, date_key as gold_dk, n_total as gold_n_total, capacity_total as gold_cap
    from {{ ref('fact_daily_summary') }}
),
s as (
    select d.chokepoint_id as silver_cp,
           year(sd.transit_date) * 10000 + month(sd.transit_date) * 100 + day(sd.transit_date) as silver_dk,
           sd.n_total as silver_n_total,
           sd.capacity as silver_cap
    from {{ ref('silver_daily_chokepoints') }} sd
    join {{ ref('dim_chokepoint') }} d on d.chokepoint_code = sd.chokepoint_id
)
select g.*, s.*
from g
full outer join s on g.gold_cp = s.silver_cp and g.gold_dk = s.silver_dk
where g.gold_cp is null
   or s.silver_cp is null
   or g.gold_n_total <> s.silver_n_total
   or abs(cast(isnull(g.gold_cap, 0) as float) - cast(isnull(s.silver_cap, 0) as float)) > 1
