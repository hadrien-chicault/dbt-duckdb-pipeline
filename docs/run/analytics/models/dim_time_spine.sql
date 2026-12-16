
    

    create  table
      "prod"."main"."dim_time_spine__dbt_tmp"
  
    
    as (
      

SELECT
    CAST(day AS DATE) AS date_day
FROM generate_series(
    DATE '2020-01-01',
    DATE '2035-12-31',
    INTERVAL 1 DAY
) AS dates(day)
    );
    
  