
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with actual as (
    select 'customer' as table_name, count(*) as actual_count
    from "northwind"."raw"."customer"
    union all
    select 'employees', count(*) from "northwind"."raw"."employees"
    union all
    select 'suppliers', count(*) from "northwind"."raw"."suppliers"
    union all
    select 'shippers', count(*) from "northwind"."raw"."shippers"
    union all
    select 'products', count(*) from "northwind"."raw"."products"
    union all
    select 'orders', count(*) from "northwind"."raw"."orders"
    union all
    select 'order_details', count(*) from "northwind"."raw"."order_details"
    union all
    select 'legacy_orders', count(*) from "northwind"."raw"."legacy_orders"
    union all
    select 'legacy_order_details', count(*) from "northwind"."raw"."legacy_order_details"
),
expected as (
    select *
    from (
        values
            ('customer', 30),
            ('employees', 9),
            ('suppliers', 10),
            ('shippers', 3),
            ('products', 45),
            ('orders', 48),
            ('order_details', 58),
            ('legacy_orders', 830),
            ('legacy_order_details', 2155)
    ) as expected_rows(table_name, expected_count)
)
select
    actual.table_name,
    actual.actual_count,
    expected.expected_count
from actual
join expected using (table_name)
where actual.actual_count != expected.expected_count
  
  
      
    ) dbt_internal_test