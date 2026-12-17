
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with actual as (
    select 'dim_customer' as model_name, count(*) as actual_count
    from "northwind"."main_warehouse"."dim_customer"
    union all
    select 'dim_employee', count(*) from "northwind"."main_warehouse"."dim_employee"
    union all
    select 'dim_product', count(*) from "northwind"."main_warehouse"."dim_product"
    union all
    select 'dim_shipper', count(*) from "northwind"."main_warehouse"."dim_shipper"
    union all
    select 'dim_date', count(*) from "northwind"."main_warehouse"."dim_date"
    union all
    select 'fact_sales', count(*) from "northwind"."main_warehouse"."fact_sales"
),
expected as (
    select *
    from (
        values
            ('dim_customer', 29),
            ('dim_employee', 9),
            ('dim_product', 45),
            ('dim_shipper', 4),
            ('dim_date', 1461),
            ('fact_sales', 2213)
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