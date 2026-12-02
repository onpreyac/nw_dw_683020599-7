select
    cast(nullif(split_part(cast(supplier_ids as varchar), ';', 1), '') as integer) as supplier_id,
    id as product_id,
    product_code,
    product_name,
    description,
    standard_cost,
    list_price,
    reorder_level,
    target_level,
    quantity_per_unit,
    cast(discontinued as boolean) as discontinued,
    minimum_reorder_quantity,
    replace(category, 'Dairy `dl_northwind`.`products`', 'Dairy products') as category,
    attachments
from {{ source('raw', 'products') }}
