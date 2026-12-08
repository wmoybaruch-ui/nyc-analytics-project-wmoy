-- status dimension for 311 service requests
-- grain: one row per distinct status value

-- code and logic similar to dim_location as each has a unique value and is assigned a surrogate key

with stg_311 as (
    select * 
    from {{ref('stg_nyc_311_dot')}}

),

distinct_statuses as (
    select distinct status
    from stg_311
    where status is not null 
),


status_dimension as (
    select
        {{dbt_utils.generate_surrogate_key(['status'])}} as status_key,

        status

    from distinct_statuses

),

-- Null placeholder row to handle NULL values
null_placeholder as (
    select
        '-1' as status_key,
        cast(null as string) as status

)

select status_key, status from status_dimension
union all
select status_key, status from null_placeholder 