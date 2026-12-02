
    

    create  table
      "northwind"."main_warehouse"."dim_shipper__dbt_tmp"
  
    
    as (
      with known_shippers as (
    select
        cast(row_number() over (order by shipper_id) as integer) as shipper_key,
        shipper_id,
        shipper_company,
        last_name,
        first_name,
        email_address,
        job_title,
        business_phone,
        home_phone,
        mobile_phone,
        fax_number,
        address,
        city,
        state_province,
        zip_postal_code,
        country_region,
        web_page,
        notes,
        attachments
    from "northwind"."main_staging"."stg_shippers"
),
unknown_shipper as (
    select
        0 as shipper_key,
        0 as shipper_id,
        'Unknown' as shipper_company,
        cast(null as varchar) as last_name,
        cast(null as varchar) as first_name,
        cast(null as varchar) as email_address,
        cast(null as varchar) as job_title,
        cast(null as varchar) as business_phone,
        cast(null as varchar) as home_phone,
        cast(null as varchar) as mobile_phone,
        cast(null as varchar) as fax_number,
        cast(null as varchar) as address,
        cast(null as varchar) as city,
        cast(null as varchar) as state_province,
        cast(null as varchar) as zip_postal_code,
        cast(null as varchar) as country_region,
        cast(null as varchar) as web_page,
        cast(null as varchar) as notes,
        cast(null as varchar) as attachments
)
select
    shipper_key,
    shipper_id,
    shipper_company,
    last_name,
    first_name,
    email_address,
    job_title,
    business_phone,
    home_phone,
    mobile_phone,
    fax_number,
    address,
    city,
    state_province,
    zip_postal_code,
    country_region,
    web_page,
    notes,
    attachments,
    current_timestamp as insertion_timestamp
from unknown_shipper

union all

select
    shipper_key,
    shipper_id,
    shipper_company,
    last_name,
    first_name,
    email_address,
    job_title,
    business_phone,
    home_phone,
    mobile_phone,
    fax_number,
    address,
    city,
    state_province,
    zip_postal_code,
    country_region,
    web_page,
    notes,
    attachments,
    current_timestamp as insertion_timestamp
from known_shippers
    );
    
  