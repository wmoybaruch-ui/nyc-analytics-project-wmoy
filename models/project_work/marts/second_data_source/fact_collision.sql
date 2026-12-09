-- Fact table: NYPD vehicle collisions
-- Grain: one row per crash (collision_id, controlled in staging model)
-- using conformed dim_date and dim_location, dim_contributing_factor

-- Make sure you have access to staging and its grain
WITH stg_crashes AS (
    SELECT * FROM {{ ref('stg_nyc_vehicle_crashes') }}
),

-- All the dimensions in their own CTEs for easy reference
dim_date AS (
    SELECT * FROM {{ ref('dim_date') }}
),

dim_location AS (
    SELECT * FROM {{ ref('dim_location') }}
),

dim_contributing_factor AS (
    SELECT * FROM {{ ref('dim_contributing_factor') }}
),

-- Build initial CTE for fact table
fact AS (

    SELECT
        -- Fact's own surrogate key, from the grain (this is deduped in staging)
        {{ dbt_utils.generate_surrogate_key(['s.collision_id']) }} AS collision_key,
        -- Degenerate dimension (business identifier)
        s.collision_id,
        -- Staging guarantees crash_date: a NULL key here is a bug
        crash_d.date_key AS crash_date_key,
        -- Always will have a location key
        l.location_key,
        
        cf.contributing_factor_key,

        -- Plus the data we're passing on right from staging -> fact table
        s.latitude,
        s.longitude,
        s.number_of_pedestrians_injured,
        s.number_of_pedestrians_killed,
        s.number_of_cyclist_injured,
        s.number_of_cyclist_killed

    FROM stg_crashes s

    -- Left joins because you want all the rows from staging in the fact rep'd, with key information from dimensions
    -- JOIN ON the items that make up the surrogate key in the dimension
    LEFT JOIN dim_date crash_d
        ON CAST(s.crash_date AS DATE) = crash_d.full_date

    -- IS NOT DISTINCT FROM used so that a NULL zip matches the dim row, NULL doesn't work with equal
    LEFT JOIN dim_location l
        ON  s.borough           IS NOT DISTINCT FROM l.borough
        AND s.zip               IS NOT DISTINCT FROM l.zip

    LEFT JOIN dim_contributing_factor cf
        ON s.contributing_factor IS NOT DISTINCT FROM cf.contributing_factor_description
)

SELECT * FROM fact
