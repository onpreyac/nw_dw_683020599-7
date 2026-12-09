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