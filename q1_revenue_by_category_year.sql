-- Q1: ยอดขายของแต่ละหมวดสินค้า รายปี
select
    p.category,
    d.year,
    round(sum(f.net_amount), 2) as revenue
from warehouse.fact_sales f
join warehouse.dim_product p using (product_key)
join warehouse.dim_date d on d.date_key = f.order_date_key
group by 1, 2
order by 1, 2
