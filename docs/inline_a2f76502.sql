SELECT DISTINCT
    job_posted_at
FROM {{ source('raw', 'job_postings') }}
WHERE NULLIF(TRIM(job_posted_at), '') IS NOT NULL
ORDER BY job_posted_at