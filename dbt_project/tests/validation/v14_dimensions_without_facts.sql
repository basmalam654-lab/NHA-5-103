{{ config(severity='warn', tags=['validation']) }}
-- dimension members that never appear in a fact table
select 'chokepoint_without_facts' as issue, cast(d.chokepoint_name as varchar(200)) as detail
from {{ ref('dim_chokepoint') }} d
left join (select distinct chokepoint_id from {{ ref('fact_daily_summary') }}) f on f.chokepoint_id = d.chokepoint_id
where f.chokepoint_id is null
union all
select 'vessel_type_without_facts', cast(v.type_name as varchar(200))
from {{ ref('dim_vessel_type') }} v
left join (select distinct vessel_type_id from {{ ref('fact_daily_transit') }}) f on f.vessel_type_id = v.vessel_type_id
where f.vessel_type_id is null
