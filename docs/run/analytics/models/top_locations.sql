
    

    create  table
      "dev"."main"."top_locations__dbt_tmp"
  
    
    as (
      SELECT
    job_location,
    COUNT(*) AS postings
FROM "dev"."main"."job_postings"
GROUP BY job_location
ORDER BY postings DESC
LIMIT 10
    );
    
  