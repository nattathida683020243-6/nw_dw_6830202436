select count(*) as actual_count
from {{ ref('stg_order_details') }}
having count(*) != 58
