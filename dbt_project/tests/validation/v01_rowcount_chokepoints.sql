{{ config(severity='warn', tags=['validation']) }}
-- bronze = silver = gold for chokepoints
with c as (
    select
        (select count(*) from {{ ref('bronze_chokepoints') }}) as bronze_cnt,
        (select count(*) from {{ ref('silver_chokepoints') }}) as silver_cnt,
        (select count(*) from {{ ref('dim_chokepoint') }})     as gold_cnt
)
select * from c where bronze_cnt <> silver_cnt or silver_cnt <> gold_cnt
