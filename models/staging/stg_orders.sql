select
    'current' as source_system,
    id as order_id,
    employee_id,
    customer_id,
<<<<<<< HEAD
    cast(strptime(cast(order_date as varchar), '%m/%d/%Y %H:%M:%S') as date) as order_date,
    cast(strptime(cast(shipped_date as varchar), '%m/%d/%Y %H:%M:%S') as date) as shipped_date,
=======
    try_strptime(order_date, '%m/%d/%Y %H:%M:%S')::date as order_date,
    try_strptime(shipped_date, '%m/%d/%Y %H:%M:%S')::date as shipped_date,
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
    cast(strptime(cast(paid_date as varchar), '%m/%d/%Y %H:%M:%S') as date) as paid_date,
=======
    try_strptime(paid_date, '%m/%d/%Y %H:%M:%S')::date as paid_date,
>>>>>>> 7352637 (Add Northwind warehouse models and checks)
    notes,
    tax_rate,
    tax_status_id,
    status_id as order_status_id
from {{ source('raw', 'orders') }}
