SELECT *
FROM ( -- Subquery start here
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
) AS january_jobs
LIMIT 10;
-- subqeuery end here

WITH january_jobs AS (
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
)
SELECT *
FROM january_jobs
LIMIT 10;

SELECT 
    company_id,
    name AS company_name
FROM company_dim
WHERE company_id IN (
    SELECT 
        company_id
    FROM 
        job_postings_fact
    WHERE 
        job_no_degree_mention = TRUE 
    ORDER BY
         company_id
)


WITH company_job_count AS (
    SELECT
        company_id,
        COUNT(*) AS total_job_postings
    FROM 
        job_postings_fact
    GROUP BY 
        company_id
)
SELECT 
    company_dim.name AS company_name,
    company_job_count.total_job_postings,
    CASE
        WHEN company_job_count.total_job_postings < 10 THEN 'Small company'
        WHEN company_job_count.total_job_postings BETWEEN 10 AND 50 THEN 'Medium company'
        ELSE 'Large company'
    END AS company_size
FROM 
    company_dim
LEFT JOIN 
    company_job_count ON  company_job_count.company_id = company_dim.company_id
ORDER BY 
    company_job_count.total_job_postings DESC;



WITH highest_skill_count AS (
    SELECT 
        skill_id,
        COUNT(*) AS skill_count
    FROM 
        skills_job_dim
    GROUP BY 
        skill_id
    ORDER BY 
        skill_count DESC
)
SELECT 
    skills_dim.skill_id,
    skills_dim.skills AS skill_name,
    highest_skill_count.skill_count
FROM skills_dim
JOIN highest_skill_count ON skills_dim.skill_id = highest_skill_count.skill_id
ORDER BY highest_skill_count.skill_count DESC
LIMIT 10;

WITH remote_jobs_skills AS (
    SELECT 
        skill_id,
        COUNT(*) AS skill_count
    FROM
        skills_job_dim AS skills_to_job
    INNER JOIN
        job_postings_fact AS job_postings ON job_postings.job_id = skills_to_job.job_id
    WHERE 
        job_postings.job_work_from_home = TRUE
    GROUP BY
        skill_id
)
SELECT 
    skills.skill_id,
    skills AS skill_name,
    skill_count
FROM 
    remote_jobs_skills
INNER JOIN 
    skills_dim AS skills ON skills.skill_id = remote_jobs_skills.skill_id
ORDER BY 
    skill_count DESC
LIMIT 5;