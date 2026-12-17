
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with actual as (
    select 'raw.customer' as table_name, count(*) as actual_count
    from "northwind"."raw"."customer"
    union all
    select 'raw.employees', count(*) from "northwind"."raw"."employees"
    union all
    select 'raw.suppliers', count(*) from "northwind"."raw"."suppliers"
    union all
    select 'raw.shippers', count(*) from "northwind"."raw"."shippers"
    union all
    select 'raw.products', count(*) from "northwind"."raw"."products"
    union all
    select 'raw.orders', count(*) from "northwind"."raw"."orders"
    union all
    select 'raw.order_details', count(*) from "northwind"."raw"."order_details"
    union all
    select 'raw.legacy_orders', count(*) from "northwind"."raw"."legacy_orders"
    union all
    select 'raw.legacy_order_details', count(*) from "northwind"."raw"."legacy_order_details"
    union all
    select 'main_staging.stg_customers', count(*) from "northwind"."main_staging"."stg_customers"
    union all
    select 'main_staging.stg_employees', count(*) from "northwind"."main_staging"."stg_employees"
    union all
    select 'main_staging.stg_suppliers', count(*) from "northwind"."main_staging"."stg_suppliers"
    union all
    select 'main_staging.stg_shippers', count(*) from "northwind"."main_staging"."stg_shippers"
    union all
    select 'main_staging.stg_products', count(*) from "northwind"."main_staging"."stg_products"
    union all
    select 'main_staging.stg_orders', count(*) from "northwind"."main_staging"."stg_orders"
    union all
    select 'main_staging.stg_order_details', count(*) from "northwind"."main_staging"."stg_order_details"
    union all
    select 'main_staging.stg_legacy_orders', count(*) from "northwind"."main_staging"."stg_legacy_orders"
    union all
    select 'main_staging.stg_legacy_order_details', count(*) from "northwind"."main_staging"."stg_legacy_order_details"
    union all
    select 'main_warehouse.dim_customer', count(*) from "northwind"."main_warehouse"."dim_customer"
    union all
    select 'main_warehouse.dim_employee', count(*) from "northwind"."main_warehouse"."dim_employee"
    union all
    select 'main_warehouse.dim_product', count(*) from "northwind"."main_warehouse"."dim_product"
    union all
    select 'main_warehouse.dim_shipper', count(*) from "northwind"."main_warehouse"."dim_shipper"
    union all
    select 'main_warehouse.dim_date', count(*) from "northwind"."main_warehouse"."dim_date"
    union all
    select 'main_warehouse.fact_sales', count(*) from "northwind"."main_warehouse"."fact_sales"
),
expected as (
    select *
    from (
        values
            ('raw.customer', 30),
            ('raw.employees', 9),
            ('raw.suppliers', 10),
            ('raw.shippers', 3),
            ('raw.products', 45),
            ('raw.orders', 48),
            ('raw.order_details', 58),
            ('raw.legacy_orders', 830),
            ('raw.legacy_order_details', 2155),
            ('main_staging.stg_customers', 29),
            ('main_staging.stg_employees', 9),
            ('main_staging.stg_suppliers', 10),
            ('main_staging.stg_shippers', 3),
            ('main_staging.stg_products', 45),
            ('main_staging.stg_orders', 48),
            ('main_staging.stg_order_details', 58),
            ('main_staging.stg_legacy_orders', 830),
            ('main_staging.stg_legacy_order_details', 2155),
            ('main_warehouse.dim_customer', 29),
            ('main_warehouse.dim_employee', 9),
            ('main_warehouse.dim_product', 45),
            ('main_warehouse.dim_shipper', 4),
            ('main_warehouse.dim_date', 1461),
            ('main_warehouse.fact_sales', 2213)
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