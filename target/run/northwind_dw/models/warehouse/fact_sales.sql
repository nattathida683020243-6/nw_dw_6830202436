
    

    create  table
      "northwind"."main_warehouse"."fact_sales__dbt_tmp"
  
    
    as (
      with orders as (
    select
        source_system,
        order_id,
        employee_id,
        customer_id,
        order_date,
        shipped_date,
        paid_date,
        shipper_id
    from "northwind"."main_staging"."stg_orders"

    union all

    select
        source_system,
        order_id,
        employee_id,
        customer_id,
        order_date,
        shipped_date,
        paid_date,
        shipper_id
    from "northwind"."main_staging"."stg_legacy_orders"
),
order_details as (
    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from "northwind"."main_staging"."stg_order_details"

    union all

    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from "northwind"."main_staging"."stg_legacy_order_details"
),
order_lines as (
    select
        o.source_system,
        o.order_id,
        o.employee_id,
        o.customer_id,
        o.order_date,
        o.shipped_date,
        o.paid_date,
        o.shipper_id,
        d.product_id,
        d.quantity,
        d.unit_price,
        d.discount,
        d.status_id,
        d.date_allocated,
        d.purchase_order_id,
        d.inventory_id,
        cast(
            cast(d.quantity as decimal(18, 4))
            * cast(d.unit_price as decimal(18, 4))
            * (1 - cast(d.discount as decimal(5, 2)))
            as decimal(18, 4)
        ) as net_amount
    from orders as o
    inner join order_details as d
        on o.source_system = d.source_system
        and o.order_id = d.order_id
)
select
    dd.date_key as order_date_key,
    dc.customer_key,
    de.employee_key,
    dp.product_key,
    coalesce(ds.shipper_key, 0) as shipper_key,
    ol.source_system,
    ol.order_id,
    ol.quantity,
    ol.unit_price,
    ol.discount,
    ol.net_amount,
    ol.status_id,
    ol.date_allocated,
    ol.purchase_order_id,
    ol.inventory_id,
    ol.shipped_date,
    ol.paid_date,
    current_timestamp as insertion_timestamp
from order_lines as ol
left join "northwind"."main_warehouse"."dim_date" as dd
    on ol.order_date = dd.date_day
left join "northwind"."main_warehouse"."dim_customer" as dc
    on ol.customer_id = dc.customer_id
left join "northwind"."main_warehouse"."dim_employee" as de
    on ol.employee_id = de.employee_id
left join "northwind"."main_warehouse"."dim_product" as dp
    on ol.product_id = dp.product_id
left join "northwind"."main_warehouse"."dim_shipper" as ds
    on ol.shipper_id = ds.shipper_id
    );
    
  