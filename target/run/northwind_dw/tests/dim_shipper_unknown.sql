
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  select count(*) as unknown_shipper_count
from "northwind"."main_warehouse"."dim_shipper"
having count(*) filter (
    where shipper_key = 0 and shipper_company = 'Unknown'
) != 1
  
  
      
    ) dbt_internal_test