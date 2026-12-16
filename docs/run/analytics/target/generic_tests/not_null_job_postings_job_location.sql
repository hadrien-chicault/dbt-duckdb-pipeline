
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select job_location
from "dev"."main"."job_postings"
where job_location is null



  
  
      
    ) dbt_internal_test