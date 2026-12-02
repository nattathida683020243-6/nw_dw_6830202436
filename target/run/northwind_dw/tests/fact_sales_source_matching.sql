
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with orders as (
    select source_system, order_id
    from "northwind"."main_staging"."stg_orders"

    union all

    select source_system, order_id
    from "northwind"."main_staging"."stg_legacy_orders"
),
order_details as (
    select source_system, order_id, product_id
    from "northwind"."main_staging"."stg_order_details"

    union all

    select source_system, order_id, product_id
    from "northwind"."main_staging"."stg_legacy_order_details"
),
expected as (
    select
        o.source_system,
        o.order_id,
        d.product_id,
        count(*) as row_count
    from orders as o
    inner join order_details as d
        on o.source_system = d.source_system
        and o.order_id = d.order_id
    group by o.source_system, o.order_id, d.product_id
),
actual as (
    select
        f.source_system,
        f.order_id,
        p.product_id,
        count(*) as row_count
    from "northwind"."main_warehouse"."fact_sales" as f
    inner join "northwind"."main_warehouse"."dim_product" as p
        on f.product_key = p.product_key
    group by f.source_system, f.order_id, p.product_id
)
select
    coalesce(e.source_system, a.source_system) as source_system,
    coalesce(e.order_id, a.order_id) as order_id,
    coalesce(e.product_id, a.product_id) as product_id
from expected as e
full outer join actual as a
    on e.source_system = a.source_system
    and e.order_id = a.order_id
    and e.product_id = a.product_id
where e.row_count is distinct from a.row_count
  
  
      
    ) dbt_internal_test