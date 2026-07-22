SELECT 
    job_title,
    salary_year_avg,
    CASE 
        WHEN salary_year_avg > 130000 THEN 'High Salary'
        WHEN salary_year_avg BETWEEN 85000 AND 130000 THEN 'Standard Salary'
        ELSE 'Low Salary'
    END AS salary_bucket
FROM 
    job_postings_fact
WHERE 
    job_title LIKE '%Data Analyst%'
    AND salary_year_avg IS NOT NULL
ORDER BY 
    salary_year_avg DESC;