
  
  create view "northwind"."main_staging"."stg_orders__dbt_tmp" as (
    select
    'current' as source_system,
    id as order_id,
    employee_id,
    customer_id,
    cast(try_strptime(cast(order_date as varchar), '%m/%d/%Y %H:%M:%S') as date) as order_date,
    cast(try_strptime(cast(shipped_date as varchar), '%m/%d/%Y %H:%M:%S') as date) as shipped_date,
    shipper_id,
    ship_name,
    ship_address,
    ship_city,
    ship_state_province,
    ship_zip_postal_code,
    ship_country_region,
    shipping_fee,
    taxes,
    payment_type,
    cast(try_strptime(cast(paid_date as varchar), '%m/%d/%Y %H:%M:%S') as date) as paid_date,
    notes,
    tax_rate,
    tax_status_id,
    status_id as order_status_id
from "northwind"."raw"."orders"
  );
