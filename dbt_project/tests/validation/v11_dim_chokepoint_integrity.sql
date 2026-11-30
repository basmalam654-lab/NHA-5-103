{{ config(tags=['validation']) }}
-- dim_chokepoint: valid coordinates and every code exists in silver
select 'bad_coordinates' as issue, cast(chokepoint_code as varchar(100)) as detail
from {{ ref('dim_chokepoint') }}
where latitude is null or longitude is null
   or latitude not between -90 and 90
   or longitude not between -180 and 180
union all
select 'code_not_in_silver', cast(d.chokepoint_code as varchar(100))
from {{ ref('dim_chokepoint') }} d
left join {{ ref('silver_chokepoints') }} s on s.chokepoint_id = d.chokepoint_code
where s.chokepoint_id is null
