
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select count(*) as actual_count
from "northwind"."main_staging"."stg_order_details"
having count(*) != 58
  
  
      
    ) dbt_internal_test