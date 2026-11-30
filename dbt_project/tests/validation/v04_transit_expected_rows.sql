{{ config(severity='warn', tags=['validation']) }}
-- fact_daily_transit should have (summary rows x number of vessel types) rows
with c as (
    select
        (select count(*) from {{ ref('fact_daily_summary') }}) as summary_rows,
        (select count(*) from {{ ref('dim_vessel_type') }})    as vessel_types,
        (select count(*) from {{ ref('fact_daily_transit') }}) as transit_rows
)
select *, summary_rows * vessel_types as expected_transit_rows
from c
where transit_rows <> summary_rows * vessel_types
