select
    id as employee_id,
    * exclude (id)
from {{ source('raw','employees')}}