-- ==============================================================================
-- PROJECT: Data Cleaning using MySQL
-- DATASET: Layoffs (Source: Kaggle)
-- OBJECTIVE: Remove duplicates, fix inconsistencies, handle missing values,
--            and prepare the dataset for exploratory data analysis.
-- ==============================================================================


-- ------------------------------------------------------------------------------
-- STEP 1: CREATE A STAGING TABLE
-- Purpose: Create a copy of the original dataset to preserve the raw data
--          throughout the cleaning process.
-- ------------------------------------------------------------------------------

DROP TABLE IF EXISTS layoff_staging;

CREATE TABLE layoff_staging
LIKE layoffs;

INSERT INTO layoff_staging
SELECT *
FROM layoffs;

-- ------------------------------------------------------------------------------
-- STEP 2: REMOVING DUPLICATES
-- Purpose: Identify duplicate records using the ROW_NUMBER() window function
--          and store the results in a new staging table.
-- ------------------------------------------------------------------------------

DROP TABLE IF EXISTS layoff_staging2;

CREATE TABLE layoff_staging2 (
    company TEXT,
    location TEXT,
    industry TEXT,
    total_laid_off INT DEFAULT NULL,
    percentage_laid_off DECIMAL(5,2),
    `date` TEXT,
    stage TEXT,
    country TEXT,
    funds_raised_millions INT DEFAULT NULL,
    row_num INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO layoff_staging2
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY company, location, industry, total_laid_off,
                     percentage_laid_off, `date`, stage, country,
                     funds_raised_millions
    ) AS row_num
FROM layoff_staging;

DELETE
FROM layoff_staging2
WHERE row_num > 1;

-- ------------------------------------------------------------------------------
-- STEP 3: STANDARDIZING DATA
-- Purpose: Correct inconsistent company names, industry categories, location
--          names, country formatting, and date formats.
-- ------------------------------------------------------------------------------

-- Trimming extra whitespaces

UPDATE layoff_staging2
SET company = TRIM(company);

UPDATE layoff_staging2
SET industry = TRIM(industry);

UPDATE layoff_staging2
SET location = TRIM(location);

UPDATE layoff_staging2
SET country = TRIM(country);

-- Standardizing industry names

UPDATE layoff_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- Correcting date format

UPDATE layoff_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- Changing date column data type

ALTER TABLE layoff_staging2
MODIFY COLUMN `date` DATE;

-- Fixing typos and special characters in location names

UPDATE layoff_staging2
SET location = 'Dusseldorf'
WHERE location LIKE 'DÃ¼sseldorf%';

UPDATE layoff_staging2
SET location = 'Malmo'
WHERE location LIKE 'MalmÃ%';

UPDATE layoff_staging2
SET location = 'Florianopolis'
WHERE location LIKE 'FlorianÃ³polis%';

-- Correcting country name formatting

UPDATE layoff_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';


-- ------------------------------------------------------------------------------
-- STEP 4: HANDLING NULL AND MISSING VALUES
-- Purpose: Populate missing industry values using matching company records
--          and remove records without sufficient layoff information.
-- ------------------------------------------------------------------------------

-- Populating NULL industry values for the same companies

UPDATE layoff_staging2 t1
JOIN layoff_staging2 t2
    ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry = '')
  AND (t2.industry IS NOT NULL AND t2.industry != '');

-- Removing records with missing layoff information

DELETE
FROM layoff_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;


-- ------------------------------------------------------------------------------
-- STEP 5: REMOVING UNNECESSARY COLUMNS
-- Purpose: Remove the temporary row number column used during duplicate
--          identification.
-- ------------------------------------------------------------------------------

ALTER TABLE layoff_staging2
DROP COLUMN row_num;

-- ==============================================================================
-- FINAL CHECK: VIEWING THE FULLY CLEANED DATASET
-- ==============================================================================

SELECT *
FROM layoff_staging2;

-- ==============================================================================
-- END OF DATA CLEANING
-- ==============================================================================
