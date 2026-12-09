-- Q1: ยอดขายของแต่ละหมวดสินค้า รายปี
select
    p.category,
    d.year,
    round(sum(f.net_amount), 2) as revenue
from main_warehouse.fact_sales f
join main_warehouse.dim_product p using (product_key)
join main_warehouse.dim_date d on d.date_key = f.order_date_key
group by 1, 2
order by 1, 2

-- Q2: ลูกค้า 5 อันดับแรกตามยอดขาย และอยู่เมืองใด 
SELECT
    dc.company,
    dc.city,
    COUNT(DISTINCT (fs.source_system, fs.order_id)) AS orders,
    ROUND(SUM(fs.net_amount), 2) AS revenue
FROM main_warehouse.fact_sales AS fs
JOIN main_warehouse.dim_customer AS dc
    ON fs.customer_key = dc.customer_key
GROUP BY dc.customer_key, dc.company, dc.city
ORDER BY revenue DESC, dc.company
LIMIT 5;

-- Q3: ยอดขายของพนักงานแต่ละคน รายปี
SELECT
    concat_ws(' ', e.first_name, e.last_name) AS employee,
    d.year,
    ROUND(SUM(f.net_amount), 2) AS revenue
FROM main_warehouse.fact_sales AS f
JOIN main_warehouse.dim_employee AS e
    ON f.employee_key = e.employee_key
JOIN main_warehouse.dim_date AS d
    ON f.order_date_key = d.date_key
GROUP BY e.employee_key, e.first_name, e.last_name, d.year
ORDER BY employee, d.year;