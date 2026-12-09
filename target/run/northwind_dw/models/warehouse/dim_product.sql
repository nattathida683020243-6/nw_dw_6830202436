
    

    create  table
      "northwind"."main_warehouse"."dim_product__dbt_tmp"
  
    
    as (
      with product as (
    select * from "northwind"."main_staging"."stg_products"
),

suppliers as (
    select * from "northwind"."main_staging"."stg_suppliers"
)

select
    cast(row_number() over (order by p.product_id) as integer) as product_key,
    p.product_id,
    p.supplier_id,
    coalesce(s.supplier_company, 'N/A') as supplier_company,
    p.product_code,
    p.product_name,
    p.description,
    p.standard_cost,
    p.list_price,
    p.reorder_level,
    p.target_level,
    p.quantity_per_unit,
    p.discontinued,
    p.minimum_reorder_quantity,
    p.category,
    p.attachments,
    current_timestamp as insertion_timestamp
from "northwind"."main_staging"."stg_products" as p
left join "northwind"."main_staging"."stg_suppliers" as s
    on p.supplier_id = s.supplier_id
    );
    
  