{{ config(severity='warn', tags=['validation']) }}
-- bronze daily = silver daily = fact_daily_summary
with c as (
    select
        (select count(*) from {{ ref('bronze_daily_chokepoints') }}) as bronze_cnt,
        (select count(*) from {{ ref('silver_daily_chokepoints') }}) as silver_cnt,
        (select count(*) from {{ ref('fact_daily_summary') }})       as gold_cnt
)
select * from c where bronze_cnt <> silver_cnt or silver_cnt <> gold_cnt
