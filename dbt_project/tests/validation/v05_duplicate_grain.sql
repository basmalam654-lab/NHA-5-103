{{ config(tags=['validation']) }}
-- duplicated grain in the facts and the bridge
select 'fact_daily_summary' as tbl,
       cast(chokepoint_id as varchar(100)) + '|' + cast(date_key as varchar(100)) as grain_key,
       count(*) as n
from {{ ref('fact_daily_summary') }}
group by chokepoint_id, date_key
having count(*) > 1
union all
select 'fact_daily_transit',
       cast(chokepoint_id as varchar(100)) + '|' + cast(date_key as varchar(100)) + '|' + cast(vessel_type_id as varchar(100)),
       count(*)
from {{ ref('fact_daily_transit') }}
group by chokepoint_id, date_key, vessel_type_id
having count(*) > 1
union all
select 'bridge_event_chokepoint',
       cast(event_id as varchar(100)) + '|' + cast(chokepoint_id as varchar(100)),
       count(*)
from {{ ref('bridge_event_chokepoint') }}
group by event_id, chokepoint_id
having count(*) > 1
