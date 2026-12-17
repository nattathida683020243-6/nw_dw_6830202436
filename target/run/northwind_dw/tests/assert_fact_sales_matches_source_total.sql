
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with source_total as (
    select sum(quantity * unit_price * (1 - discount)) as amount
    from (
        select quantity, unit_price, discount
        from "northwind"."raw"."order_details"

        union all

        select quantity, unit_price, discount
        from "northwind"."raw"."legacy_order_details"
    ) as source_lines
),
warehouse_total as (
    select sum(net_amount) as amount
    from "northwind"."main_warehouse"."fact_sales"
)
select
    s.amount as source_amount,
    w.amount as warehouse_amount,
    w.amount - s.amount as difference
from source_total as s
cross join warehouse_total as w
where abs(w.amount - s.amount) > 0.01
  
  
      
    ) dbt_internal_test