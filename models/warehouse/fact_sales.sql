with current_orders as (
    select * from {{ ref('stg_orders') }}
),
legacy_orders as (
    select * from {{ ref('stg_legacy_orders') }}
),
orders as (
    select * from current_orders
    union all
    select * from legacy_orders
),
current_details as (
    select * from {{ ref('stg_order_details') }}
),
legacy_details as (
    select * from {{ ref('stg_legacy_order_details') }}
),
details as (
    select * from current_details
    union all
    select * from legacy_details
)
select
    cast(strftime(o.order_date, '%Y%m%d') as integer) as order_date_key,
    dc.customer_key,
    de.employee_key,
    dp.product_key,
    coalesce(ds.shipper_key, 0) as shipper_key,
    d.source_system,
    d.order_id,
    d.quantity,
    d.unit_price,
    d.discount,
    d.quantity * d.unit_price * (1 - d.discount) as net_amount,
    d.status_id,
    d.date_allocated,
    d.purchase_order_id,
    d.inventory_id,
    o.shipped_date,
    o.paid_date,
    current_timestamp as insertion_timestamp
from details d
join orders o
  on d.source_system = o.source_system
 and d.order_id = o.order_id
join {{ ref('dim_customer') }} dc
  on o.customer_id = dc.customer_id
join {{ ref('dim_employee') }} de
  on o.employee_id = de.employee_id
join {{ ref('dim_product') }} dp
  on d.product_id = dp.product_id
left join {{ ref('dim_shipper') }} ds
  on o.shipper_id = ds.shipper_id
