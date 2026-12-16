
    

    create  table
      "prod"."main"."jobs_per_month__dbt_tmp"
  
    
    as (
      SELECT 
    DATE_TRUNC('month', search_date) AS month, 
    search_term AS role,
    COUNT(*) AS postings
FROM "prod"."main"."job_postings"
GROUP BY month, role
ORDER BY month, role
    );
    
  