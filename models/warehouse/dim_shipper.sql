with shippers as (
    select
        cast(shipper_id as bigint) as shipper_id,
        shipper_company,
        city,
        state_province,
        country_region
    from {{ ref('stg_shippers') }}
),
shipper_dimension as (
    select
        row_number() over (order by shipper_id) as shipper_key,
        shipper_id,
        shipper_company,
        city,
        state_province,
        country_region,
        current_timestamp as insertion_timestamp
    from shippers
),
unknown_shipper as (
    select
        0::bigint as shipper_key,
        null::bigint as shipper_id,
        'Unknown' as shipper_company,
        null::varchar as city,
        null::varchar as state_province,
        null::varchar as country_region,
        current_timestamp as insertion_timestamp
)
select * from unknown_shipper
union all
select * from shipper_dimension
