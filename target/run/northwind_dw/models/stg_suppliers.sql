
  
  create view "northwind"."main"."stg_suppliers__dbt_tmp" as (
    select
    id          as supplier_id,
    company     as supplier_company,
    city,
    state_province,
    country_region
from "northwind"."raw"."suppliers"
  );
