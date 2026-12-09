
-- ==============================================================================
-- PROJECT: Exploratory Data Analysis using MySQL
-- DATASET: Layoffs (Source: Kaggle)
-- OBJECTIVE: Explore layoff trends across companies, industries, countries,
--            time periods, company stages, and funding levels.
-- ==============================================================================



-- ==============================================================================
-- 1. UNDERSTANDING THE DATASET
-- ==============================================================================


-- Inspecting the dataset
SELECT *
FROM layoff_staging2;

-- Understanding the overall dataset
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT company) AS total_companies,
    SUM(total_laid_off) AS total_layoffs,
    ROUND(AVG(total_laid_off), 2) AS avg_layoffs_per_record,
    COUNT(DISTINCT industry) AS total_industries
FROM layoff_staging2;

-- Identifying the date range
SELECT
    MIN(`date`) AS first_layoff_date,
    MAX(`date`) AS last_layoff_date
FROM layoff_staging2;

-- Identifying the highest and lowest layoff percentages
SELECT
    MAX(percentage_laid_off) AS highest_layoff_percentage,
    MIN(percentage_laid_off) AS lowest_layoff_percentage
FROM layoff_staging2
WHERE percentage_laid_off IS NOT NULL;

-- Identifying companies with 100% layoffs
SELECT *
FROM layoff_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC, funds_raised_millions DESC;

-- ==============================================================================
-- 2. COMPANY-WISE ANALYSIS
-- ==============================================================================


-- Identifying the top 10 companies by total layoffs
SELECT
    company,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE company IS NOT NULL
GROUP BY company
ORDER BY total_layoffs DESC
LIMIT 10;

-- Identifying companies with above-average layoff percentages

WITH company_layoffs AS
(
    SELECT
        *,
        ROW_NUMBER() OVER(
            PARTITION BY company
            ORDER BY total_laid_off DESC
        ) AS row_num
    FROM layoff_staging2
    WHERE company IS NOT NULL
		AND percentage_laid_off >
          (SELECT AVG(percentage_laid_off)
           FROM layoff_staging2)
)
SELECT *
FROM company_layoffs
WHERE row_num = 1
ORDER BY total_laid_off DESC;

-- Identifying the top 5 companies by layoffs within each industry
WITH company_industry AS
(
    SELECT
        company,
        industry,
        SUM(total_laid_off) AS total_layoffs
    FROM layoff_staging2
    WHERE company IS NOT NULL
      AND industry IS NOT NULL
    GROUP BY company, industry
),
company_rank AS
(
    SELECT
        *,
        DENSE_RANK() OVER(
            PARTITION BY industry
            ORDER BY total_layoffs DESC
        ) AS company_rank
    FROM company_industry
)
SELECT *
FROM company_rank
WHERE company_rank <= 5
ORDER BY industry, company_rank;


-- ==============================================================================
-- 3. INDUSTRY-WISE ANALYSIS
-- ==============================================================================


-- Identifying total layoffs by industry
SELECT
    industry,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY total_layoffs DESC;

-- Identifying industries with the highest average layoffs
SELECT
    industry,
    ROUND(AVG(total_laid_off), 2) AS avg_layoffs
FROM layoff_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY avg_layoffs DESC;

-- Identifying the contribution of each industry to total layoffs
SELECT
    industry,
    SUM(total_laid_off) AS industry_layoffs,
    ROUND(
        SUM(total_laid_off) * 100.0 /
        (SELECT SUM(total_laid_off)
         FROM layoff_staging2),
        2
    ) AS industry_contribution
FROM layoff_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY industry_contribution DESC;

-- Ranking industries by total layoffs
SELECT
    DENSE_RANK() OVER(
        ORDER BY SUM(total_laid_off) DESC
    ) AS industry_rank,
    industry,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY industry_rank;


-- ==============================================================================
-- 4. LOCATION-WISE ANALYSIS
-- ==============================================================================


-- Identifying total layoffs by country
SELECT
    country,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE country IS NOT NULL
GROUP BY country
ORDER BY total_layoffs DESC;

-- Identifying total layoffs by location within each country
SELECT
    country,
    location,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE country IS NOT NULL
  AND location IS NOT NULL
GROUP BY country, location
ORDER BY country, total_layoffs DESC;

-- Identifying the contribution of each country to total layoffs
SELECT
    country,
    SUM(total_laid_off) AS country_layoffs,
    ROUND(
        SUM(total_laid_off) * 100.0 /
        (SELECT SUM(total_laid_off)
         FROM layoff_staging2),
        2
    ) AS country_contribution
FROM layoff_staging2
WHERE country IS NOT NULL
GROUP BY country
ORDER BY country_contribution DESC;


-- ==============================================================================
-- 5. TIME-BASED ANALYSIS
-- ==============================================================================


-- Identifying total layoffs by year
SELECT
    YEAR(`date`) AS `year`,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`)
ORDER BY `year`;

-- Identifying total layoffs by calendar month across all years
SELECT
    MONTH(`date`) AS month_number,
    MONTHNAME(`date`) AS month_name,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE `date` IS NOT NULL
GROUP BY MONTH(`date`), MONTHNAME(`date`)
ORDER BY total_layoffs DESC;

-- Identifying year-over-year changes in layoffs
WITH yearly_layoffs AS
(
    SELECT
        YEAR(`date`) AS `year`,
        SUM(total_laid_off) AS total_layoffs
    FROM layoff_staging2
    WHERE `date` IS NOT NULL
    GROUP BY YEAR(`date`)
),
yearly_changes AS
(
    SELECT
        *,
        LAG(total_layoffs) OVER(
            ORDER BY `year`
        ) AS previous_year_layoffs
    FROM yearly_layoffs
)
SELECT
    *,
    ROUND(
        (total_layoffs - previous_year_layoffs) * 100.0 /
        NULLIF(previous_year_layoffs, 0),
        2
    ) AS percentage_change
FROM yearly_changes
ORDER BY `year`;

-- Total layoffs aggregated by Year and Month
SELECT MONTH(`date`) `MONTH`,
YEAR(`date`) `YEAR`,
    SUM(total_laid_off) AS total_layoffs
FROM layoff_staging2
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`), MONTH(`date`)
ORDER BY YEAR(`date`), MONTH(`date`);

-- Calculating monthly rolling layoffs 
WITH rolling_laid_off AS
(
SELECT MONTH(`date`) `MONTH`,
YEAR(`date`) `YEAR`,
sum(total_laid_off) total_off
FROM layoff_staging2
WHERE MONTH(`date`) IS NOT NULL
GROUP BY `MONTH`, `YEAR`
ORDER BY `YEAR`, `MONTH`
)
SELECT *, SUM(total_off) OVER(ORDER BY `YEAR`, `MONTH`) AS Rolling_sum
FROM rolling_laid_off;


-- ==============================================================================
-- 6. COMPANY STAGE AND FUNDING ANALYSIS
-- ==============================================================================


-- Identifying total layoffs and companies affected by company stage
SELECT
    stage,
    SUM(total_laid_off) AS total_layoffs,
    COUNT(DISTINCT company) AS companies_affected
FROM layoff_staging2
WHERE stage IS NOT NULL
  AND stage != 'Unknown'
GROUP BY stage
ORDER BY total_layoffs DESC;

-- Identifying average layoffs by company stage
SELECT
    stage,
    ROUND(AVG(total_laid_off), 0) AS avg_layoffs
FROM layoff_staging2
WHERE stage IS NOT NULL 
	AND stage != 'Unknown'
GROUP BY stage
ORDER BY avg_layoffs DESC;

-- Identifying the top 10 companies by highest recorded funding
SELECT
    company,
    MAX(funds_raised_millions) AS highest_funding
FROM layoff_staging2
WHERE company IS NOT NULL
  AND funds_raised_millions IS NOT NULL
GROUP BY company
ORDER BY highest_funding DESC
LIMIT 10;

