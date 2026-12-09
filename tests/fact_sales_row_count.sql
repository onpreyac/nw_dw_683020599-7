select count(*) as actual_rows
from {{ ref('fact_sales') }}
having count(*) <> 2213
