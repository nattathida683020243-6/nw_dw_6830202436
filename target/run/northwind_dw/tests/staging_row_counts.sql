
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with actual as (
    select 'stg_customers' as model_name, count(*) as actual_count
    from "northwind"."main_staging"."stg_customers"
    union all
    select 'stg_employees', count(*) from "northwind"."main_staging"."stg_employees"
    union all
    select 'stg_suppliers', count(*) from "northwind"."main_staging"."stg_suppliers"
    union all
    select 'stg_shippers', count(*) from "northwind"."main_staging"."stg_shippers"
    union all
    select 'stg_products', count(*) from "northwind"."main_staging"."stg_products"
    union all
    select 'stg_orders', count(*) from "northwind"."main_staging"."stg_orders"
    union all
    select 'stg_order_details', count(*) from "northwind"."main_staging"."stg_order_details"
    union all
    select 'stg_legacy_orders', count(*) from "northwind"."main_staging"."stg_legacy_orders"
    union all
    select 'stg_legacy_order_details', count(*) from "northwind"."main_staging"."stg_legacy_order_details"
),
expected as (
    select *
    from (
        values
            ('stg_customers', 29),
            ('stg_employees', 9),
            ('stg_suppliers', 10),
            ('stg_shippers', 3),
            ('stg_products', 45),
            ('stg_orders', 48),
            ('stg_order_details', 58),
            ('stg_legacy_orders', 830),
            ('stg_legacy_order_details', 2155)
    ) as expected_rows(model_name, expected_count)
)
select
    actual.model_name,
    actual.actual_count,
    expected.expected_count
from actual
join expected using (model_name)
where actual.actual_count != expected.expected_count
  
  
      
    ) dbt_internal_test