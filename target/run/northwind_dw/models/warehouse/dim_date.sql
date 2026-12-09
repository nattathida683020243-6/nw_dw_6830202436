
    

    create  table
      "northwind"."main_warehouse"."dim_date__dbt_tmp"
  
    
    as (
      with calendar as (
    select cast(calendar_day as date) as date_day
    from generate_series(
        date '2003-01-01',
        date '2006-12-31',
        interval 1 day
    ) as dates(calendar_day)
)
select
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    date_day,
    extract(year from date_day)::integer as year,
    quarter(date_day) as quarter,
    month(date_day) as month,
    strftime(date_day, '%B') as month_name,
    day(date_day) as day_of_month,
    dayofweek(date_day) as day_of_week,
    strftime(date_day, '%A') as day_name,
    dayofweek(date_day) in (0, 6) as is_weekend,
    current_timestamp as insertion_timestamp
from calendar
    );
    
  