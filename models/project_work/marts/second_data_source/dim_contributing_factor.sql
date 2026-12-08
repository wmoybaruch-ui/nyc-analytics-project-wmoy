-- contributing factor dimension for NYPD vehicle collisions
-- grain: one row per primary contributing factor(vehicle1)

-- similar to dim_status another sign column look up with unique value and assigned surrogate key

with stg_crashes as (
    select *
    from {{ ref('stg_nyc_vehicle_crashes')}}
),

distinct_factors as (
    select distinct
        contributing_factor
    from stg_crashes
    where contributing_factor is not null 
),

contributing_factor_dimension as (
    select 
        {{dbt_utils.generate_surrogate_key(['contributing_factor']) }} as contributing_factor_key,

        contributing_factor
    from distinct_factors
),

-- Null placeholder row to handle NULL values
null_placeholder as (
    select
    '-1' as contributing_factor_key,
        cast(null as string) as contributing_factor

)

select contributing_factor_key, contributing_factor from contributing_factor_dimension
union all
select contributing_factor_key, contributing_factor from null_placeholder