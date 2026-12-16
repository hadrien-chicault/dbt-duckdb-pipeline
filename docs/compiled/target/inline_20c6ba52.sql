SELECT
    COUNT(*) AS total_rows,
    COUNT(job_posted_at) AS posted_at_not_null,
    COUNT(NULLIF(TRIM(job_posted_at), '')) AS posted_at_not_empty,
    COUNT(job_id) AS job_id_not_null,
    COUNT(NULLIF(TRIM(job_id), '')) AS job_id_not_empty
FROM '../data/raw/raw_job_postings_*.parquet'