{{ config(severity='warn', tags=['validation']) }}
-- silver calculated columns must be logically correct
select 'tanker_share_out_of_range' as issue,
       cast(transit_date as varchar(30)) + '|' + chokepoint_id as detail
from {{ ref('silver_daily_chokepoints') }}
where tanker_share_of_vessels < 0 or tanker_share_of_vessels > 1
union all
select 'total_not_cargo_plus_tanker',
       cast(transit_date as varchar(30)) + '|' + chokepoint_id
from {{ ref('silver_daily_chokepoints') }}
where n_total <> n_cargo + n_tanker
union all
select 'negative_avg_capacity',
       cast(transit_date as varchar(30)) + '|' + chokepoint_id
from {{ ref('silver_daily_chokepoints') }}
where avg_capacity_per_vessel < 0
union all
select 'negative_duration', cast(event_id as varchar(100))
from {{ ref('silver_disruptions') }}
where duration_days < 0
union all
select 'negative_population', cast(event_id as varchar(100))
from {{ ref('silver_disruptions') }}
where affected_population < 0
