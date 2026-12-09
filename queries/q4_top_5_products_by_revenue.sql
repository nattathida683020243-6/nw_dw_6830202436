-- Q4: สินค้าขายดี 5 อันดับแรกตามยอดขาย
select
    p.product_name,
    p.category,
    sum(f.quantity) as quantity,
    round(sum(f.net_amount), 2) as revenue
from main_warehouse.fact_sales as f
join main_warehouse.dim_product as p using (product_key)
group by p.product_name, p.category
order by revenue desc, quantity desc, p.product_name
limit 5
