-- Q2: ลูกค้า 5 อันดับแรกตามยอดขาย
select
    c.company,
    c.city,
    count(distinct (f.source_system, f.order_id)) as orders,
    round(sum(f.net_amount), 2) as revenue
from main_warehouse.fact_sales as f
join main_warehouse.dim_customer as c using (customer_key)
group by c.company, c.city
order by revenue desc, c.company, c.city
limit 5
