{{ config(severity='warn', tags=['validation']) }}
-- overall totals must not change between bronze and silver
with b as (
    select sum(cast(n_total as bigint)) as b_transits, sum(cast(capacity as float)) as b_capacity
    from {{ ref('bronze_daily_chokepoints') }}
),
s as (
    select sum(cast(n_total as bigint)) as s_transits, sum(cast(capacity as float)) as s_capacity
    from {{ ref('silver_daily_chokepoints') }}
)
select * from b cross join s
where b_transits <> s_transits or abs(b_capacity - s_capacity) > 1
