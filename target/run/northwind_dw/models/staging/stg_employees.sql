
  
  create view "northwind"."main_staging"."stg_employees__dbt_tmp" as (
    select distinct
    id as employee_id,
    company as employee_company,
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
from "northwind"."raw"."employees"
  );
