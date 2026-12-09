select
    'current' as source_system,
    id as order_detail_id,
    order_id,
    product_id,
    quantity,
    unit_price,
<<<<<<< HEAD
    cast(discount as decimal(10, 4)) as discount,
    status_id,
    cast(date_allocated as date) as date_allocated,
    purchase_order_id,
    inventory_id
from {{ source('raw', 'order_details') }}
=======
    cast(discount as decimal(18,4)) / 100.0 as discount,
    status_id,
    try_cast(date_allocated as date) as date_allocated,
    cast(purchase_order_id as varchar) as purchase_order_id,
    cast(inventory_id as varchar) as inventory_id
from {{ source('raw', 'order_details') }}
>>>>>>> 7352637 (Add Northwind warehouse models and checks)
