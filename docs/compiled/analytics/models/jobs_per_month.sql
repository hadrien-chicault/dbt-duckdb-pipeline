SELECT 
    DATE_TRUNC('month', search_date) AS month, 
    search_term AS role,
    COUNT(*) AS postings
FROM "prod"."main"."job_postings"
GROUP BY month, role
ORDER BY month, role