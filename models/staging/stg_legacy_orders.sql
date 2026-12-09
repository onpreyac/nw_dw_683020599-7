select
    'legacy' as source_system,
    id as order_id,
    employee_id,
    customer_id,
<<<<<<< HEAD
    cast(order_date as date) as order_date,
    cast(shipped_date as date) as shipped_date,
=======
    order_date,
    shipped_date,
>>>>>>> 7352637 (Add Northwind warehouse models and checks)
    shipper_id,
    ship_name,
    ship_address,
    ship_city,
    ship_state_province,
    ship_zip_postal_code,
    ship_country_region,
    shipping_fee,
    taxes,
    payment_type,
<<<<<<< HEAD
    cast(paid_date as date) as paid_date,
=======
    paid_date,
>>>>>>> 7352637 (Add Northwind warehouse models and checks)
    notes,
    tax_rate,
    tax_status_id,
    status_id as order_status_id
<<<<<<< HEAD
from {{ source('raw', 'legacy_orders') }}
=======
from {{ source('raw', 'legacy_orders') }}
>>>>>>> 7352637 (Add Northwind warehouse models and checks)
