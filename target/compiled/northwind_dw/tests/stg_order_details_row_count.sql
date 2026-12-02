select count(*) as actual_count
from "northwind"."main_staging"."stg_order_details"
having count(*) != 58