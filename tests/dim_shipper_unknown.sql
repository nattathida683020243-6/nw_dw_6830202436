select count(*) as unknown_shipper_count
from {{ ref('dim_shipper') }}
having count(*) filter (
    where shipper_key = 0 and shipper_company = 'Unknown'
) != 1
