{{ config(severity='warn', tags=['validation']) }}
-- events that are not linked to any chokepoint in the bridge
select e.event_id, e.event_name, e.event_type_name
from {{ ref('dim_event') }} e
left join (select distinct event_id from {{ ref('bridge_event_chokepoint') }}) b on b.event_id = e.event_id
where b.event_id is null
