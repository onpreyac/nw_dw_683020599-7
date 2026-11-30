select
    id          as shipper_id,
    company     as shipper_company,
    city,
    state_province,
    country_region
from {{source('raw','shippers')}}