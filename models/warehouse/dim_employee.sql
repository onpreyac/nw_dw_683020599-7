select
    row_number() over (order by employee_id) as employee_key,
    *,
    current_timestamp as insertion_timestamp
from {{ ref('stg_employees') }}
