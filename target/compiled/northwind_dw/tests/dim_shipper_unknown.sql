select count(*) as unknown_shipper_count
from "northwind"."main_warehouse"."dim_shipper"
having count(*) filter (
    where shipper_key = 0 and shipper_company = 'Unknown'
) != 1