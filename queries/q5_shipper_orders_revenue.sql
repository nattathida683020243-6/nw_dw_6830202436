-- Q5: จำนวนใบสั่งซื้อและยอดขายของบริษัทขนส่งแต่ละราย
select
    s.shipper_company,
    count(distinct (f.source_system, f.order_id)) as orders,
    round(sum(f.net_amount), 2) as revenue
from main_warehouse.fact_sales as f
join main_warehouse.dim_shipper as s using (shipper_key)
group by s.shipper_company
order by revenue desc, s.shipper_company
