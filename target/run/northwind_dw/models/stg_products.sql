
  
  create view "northwind"."main"."stg_products__dbt_tmp" as (
    select
    id as product_id,
    supplier_ids,
    product_code,
    product_name,
    description,
    standard_cost,
    list_price,
    reorder_level,
    target_level,
    quantity_per_unit,
    discontinued,
    minimum_reorder_quantity,
    category,
    attachments
from "northwind"."raw"."products"
  );
