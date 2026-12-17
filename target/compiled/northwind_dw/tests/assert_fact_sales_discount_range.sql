select
    source_system,
    order_id,
    product_key,
    discount
from "northwind"."main_warehouse"."fact_sales"
where discount < 0
   or discount > 1