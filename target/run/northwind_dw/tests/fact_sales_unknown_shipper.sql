
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with orders as (
    select source_system, order_id, shipper_id
    from "northwind"."main_staging"."stg_orders"

    union all

    select source_system, order_id, shipper_id
    from "northwind"."main_staging"."stg_legacy_orders"
),
order_details as (
    select source_system, order_id
    from "northwind"."main_staging"."stg_order_details"

    union all

    select source_system, order_id
    from "northwind"."main_staging"."stg_legacy_order_details"
),
expected as (
    select count(*) as row_count
    from orders as o
    inner join order_details as d
        on o.source_system = d.source_system
        and o.order_id = d.order_id
    left join "northwind"."main_warehouse"."dim_shipper" as s
        on o.shipper_id = s.shipper_id
    where s.shipper_key is null or s.shipper_key = 0
),
actual as (
    select count(*) as row_count
    from "northwind"."main_warehouse"."fact_sales"
    where shipper_key = 0
)
select expected.row_count as expected_count, actual.row_count as actual_count
from expected
cross join actual
where expected.row_count != actual.row_count
  
  
      
    ) dbt_internal_test