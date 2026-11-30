{{ config(tags=['validation']) }}
-- dim_date: no gaps, correct key, valid weekday and weekend flag
with bounds as (
    select min(full_date) as mn, max(full_date) as mx, count(*) as cnt
    from {{ ref('dim_date') }}
)
select 'gap_in_dates' as issue, cast(datediff(day, mn, mx) + 1 - cnt as varchar(50)) as detail
from bounds
where datediff(day, mn, mx) + 1 <> cnt
union all
select 'date_key_mismatch', cast(date_key as varchar(50))
from {{ ref('dim_date') }}
where date_key <> year(full_date) * 10000 + month(full_date) * 100 + day(full_date)
union all
select 'day_of_week_out_of_range', cast(date_key as varchar(50))
from {{ ref('dim_date') }}
where day_of_week not between 1 and 7
union all
select 'weekend_flag_wrong', cast(date_key as varchar(50))
from {{ ref('dim_date') }}
where case when day_of_week in (6, 7) then 1 else 0 end <> cast(is_weekend as int)
