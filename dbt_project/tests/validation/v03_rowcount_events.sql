{{ config(severity='warn', tags=['validation']) }}
-- bronze = silver = dim_event
with c as (
    select
        (select count(*) from {{ ref('bronze_disruptions') }}) as bronze_cnt,
        (select count(*) from {{ ref('silver_disruptions') }}) as silver_cnt,
        (select count(*) from {{ ref('dim_event') }})          as gold_cnt
)
select * from c where bronze_cnt <> silver_cnt or silver_cnt <> gold_cnt
