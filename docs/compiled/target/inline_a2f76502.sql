SELECT DISTINCT
    job_posted_at
FROM '../data/raw/raw_job_postings_*.parquet'
WHERE NULLIF(TRIM(job_posted_at), '') IS NOT NULL
ORDER BY job_posted_at