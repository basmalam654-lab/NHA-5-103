{{ config(tags=['validation']) }}
-- dim_event: dates, type and alert level
select 'start_date_null' as issue, cast(event_id as varchar(100)) as detail
from {{ ref('dim_event') }} where start_date is null
union all
select 'end_before_start', cast(event_id as varchar(100))
from {{ ref('dim_event') }} where end_date < start_date
union all
select 'event_type_name_null', cast(event_id as varchar(100))
from {{ ref('dim_event') }} where event_type_name is null
union all
select 'unexpected_alert_level', cast(event_id as varchar(100))
from {{ ref('dim_event') }} where alert_level not in ('RED', 'ORANGE')
union all
select 'unexpected_event_type', cast(event_id as varchar(100))
from {{ ref('dim_event') }} where event_type not in ('TC', 'EQ', 'FL', 'DR', 'WF', 'VO', 'OT')
