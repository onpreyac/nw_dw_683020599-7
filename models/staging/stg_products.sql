select
<<<<<<< HEAD
    cast(nullif(split_part(cast(supplier_ids as varchar), ';', 1), '') as integer) as supplier_id,
    id as product_id,
=======
    id as product_id,
    cast(split_part(supplier_ids, ';', 1) as bigint) as supplier_id,
>>>>>>> 7352637 (Add Northwind warehouse models and checks)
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
<<<<<<< HEAD
    replace(category, 'Dairy `dl_northwind`.`products`', 'Dairy products') as category,
=======
    case
        when category = 'Dairy `dl_northwind`.`products`' then 'Dairy products'
        else category
    end as category,
>>>>>>> 7352637 (Add Northwind warehouse models and checks)
    attachments
from {{ source('raw', 'products') }}
