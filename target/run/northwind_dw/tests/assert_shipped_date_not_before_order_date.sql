
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select
    f.source_system,
    f.order_id,
    d.date_day as order_date,
    f.shipped_date
from "northwind"."main_warehouse"."fact_sales" as f
join "northwind"."main_warehouse"."dim_date" as d
    on d.date_key = f.order_date_key
where f.shipped_date < d.date_day
  
  
      
    ) dbt_internal_test