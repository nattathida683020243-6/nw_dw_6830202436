select
    f.source_system,
    f.order_id,
    d.date_day as order_date,
    f.shipped_date
from {{ ref('fact_sales') }} as f
join {{ ref('dim_date') }} as d
    on d.date_key = f.order_date_key
where f.shipped_date < d.date_day