# Exploratory Data Analysis of Layoffs Using MySQL

## 1. Background and Overview

Workforce reductions can reflect changes in business conditions, funding availability, operating costs, and wider economic uncertainty. Understanding where and when layoffs occur can help businesses, researchers, and stakeholders identify patterns across industries, locations, company stages, and time periods.

This project performs Exploratory Data Analysis (EDA) on a global layoffs dataset using **MySQL**. The objective is to examine the scale and distribution of recorded layoffs, identify companies and industries with high layoff volumes, explore geographical and time-based patterns, and compare layoffs across company stages and funding levels.

The analysis covers the selected **COVID-19** period from **11 March 2020 to 6 March 2023**.


## 2. Repository Structure

The repository is organised to separate the source data, SQL scripts, and supporting visual outputs.

```text
├── data/           # Raw Kaggle dataset & final standardized dataset (.csv)
├── images/         # SQL query code visuals & execution result screenshots
├── scripts/        # MySQL scripts for data cleaning (SQL-01) and EDA (SQL-02)
└── README.md       # Project documentation, methodology, KPIs, and insights
```

## 3. Data Structure Overview

### Dataset Information

- **Source**   :  Kaggle
- **Dataset**  :  Layoffs (Updated 2024 Version)

### Data Dictionary

| Column | Description |
|---|---|
| `company` | Name of the company reporting the layoffs |
| `location` | City or location associated with the layoff record |
| `industry` | Industry in which the company operates |
| `total_laid_off` | Number of employees laid off in the record |
| `percentage_laid_off` | Reported proportion of the workforce laid off, expressed as a decimal |
| `date` | Date associated with the layoff record |
| `stage` | Company funding or development stage |
| `country` | Country associated with the layoff record |
| `funds_raised_millions` | Funding raised by the company, in millions |

### Data Model

The analysis uses a single cleaned table. There are no separate relational entities or table relationships in the EDA dataset. The diagram below represents the table and its attributes.

```mermaid
erDiagram
    LAYOFFS_STAGING2 {
        text company
        text location
        text industry
        int total_laid_off
        decimal percentage_laid_off
        date date
        string stage
        text country
        int funds_raised_millions
    }
```

## 4. Methodology & Workflow

The project follows a structured data preparation and analysis workflow.

1. **Data Acquisition:** Obtained the layoffs dataset from Kaggle.
2. **Data Inspection:** Reviewed the dataset structure, columns, record count, and data types.
3. **Data Cleaning:** Created staging tables, identified and removed duplicate records, standardised text values, handled missing and blank values, corrected date formats, and removed unnecessary helper columns.
4. **Exploratory Data Analysis:** Used MySQL queries to examine layoffs across companies, industries, countries, locations, time periods, company stages, and funding levels.
5. **Analysis and Interpretation:** Compared totals, averages, percentages, rankings, and changes over time to identify notable patterns.
6. **Presentation of Findings:** Consolidated the main results into an executive summary and detailed insights.

### SQL Concepts Applied

- Aggregate Functions: `SUM()`, `AVG()`, `COUNT()`, `MIN()`, `MAX()`
- Filtering and Sorting: `WHERE`, `HAVING`, `ORDER BY`, `LIMIT`
- Grouping: `GROUP BY`
- Common Table Expressions (CTEs)
- Subqueries
- Window Functions: `ROW_NUMBER()`, `DENSE_RANK()`, `LAG()`, `SUM() OVER()`
- Date Functions
- NULL Handling
- Percentage and Cumulative Calculations

## 5. Executive Summary

The analysis identifies significant concentration and variation in layoff activity across industries, countries, company stages, and time periods.

- **Overall Impact:** 383,659 layoffs were recorded across 1,628 companies and 30 industries, highlighting the scale of workforce reductions in the dataset.
- **Geographical Concentration:** The United States accounted for 256,559 layoffs (66.87%), indicating that job losses were heavily concentrated in one country.
- **Industry Contribution:** Consumer (11.78%) and Retail (11.37%) together contributed 23.15% of total layoffs, making them the two largest industry contributors.
- **Company-Level Impact:** Amazon recorded the highest number of layoffs at 18,150, followed by Google (12,000) and Meta (11,000).
- **Temporal Trends:** 2022 recorded the highest annual layoffs at 160,661. January had the highest combined monthly total across all years, with 92,037 layoffs.
- **Company Stage:** Post-IPO companies recorded 204,132 layoffs, the highest total among the company stages examined.

## 6. Insights Deep Dive

### 6.1 Company-wise Analysis

The ten companies with the highest cumulative layoffs in the dataset are:

| Company | Total Layoffs |
|---|---:|
| Amazon | 18,150 |
| Google | 12,000 |
| Meta | 11,000 |
| Salesforce | 10,090 |
| Microsoft | 10,000 |
| Philips | 10,000 |
| Ericsson | 8,500 |
| Uber | 7,585 |
| Dell | 6,650 |
| Booking.com | 4,601 |

- **115 distinct companies (7.06%)** had at least one record reporting a 100% layoff percentage.
- **442 companies (27.15%)** had at least one layoff record with a percentage above the dataset-wide average layoff percentage.

These results identify companies with high recorded layoff volumes and highlight records in which reported workforce reductions represented the entire workforce. The above-average measure is based on qualifying records, not each company's average across all its records.

### 6.2 Industry-wise Analysis

The ten industries with the highest total layoffs are:

| Industry | Total Layoffs | Contribution |
|---|---:|---:|
| Consumer | 45,182 | 11.78% |
| Retail | 43,613 | 11.37% |
| Other | 36,289 | 9.46% |
| Transportation | 33,748 | 8.80% |
| Finance | 28,344 | 7.39% |
| Healthcare | 25,953 | 6.76% |
| Food | 22,855 | 5.96% |
| Real Estate | 17,565 | 4.58% |
| Travel | 17,159 | 4.47% |
| Hardware | 13,828 | 3.60% |

Consumer and Retail together account for **23.15%** of all recorded layoffs. Consumer is the largest contributor among the listed industries, followed closely by Retail.

### 6.3 Location-wise Analysis

The five countries with the highest recorded layoffs are:

| Country | Total Layoffs | Contribution |
|---|---:|---:|
| United States | 256,559 | 66.87% |
| India | 35,993 | 9.38% |
| Netherlands | 17,220 | 4.49% |
| Sweden | 11,264 | 2.94% |
| Brazil | 10,391 | 2.71% |

The United States accounts for approximately two-thirds of all recorded layoffs in the dataset. India is the second-largest country by total layoffs.

**Bengaluru** recorded **21,787 layoffs**, the highest total among the Indian locations represented in the dataset.

### 6.4 Time-based Analysis

#### Total Layoffs by Year

| Year | Total Layoffs |
|---|---:|
| 2020 | 80,998 |
| 2021 | 15,823 |
| 2022 | 160,661 |
| 2023 | 125,677 |

The highest annual total in the reported results occurred in **2022**, with **160,661 layoffs**. The 2023 total was also substantial at **125,677**.

#### Monthly Patterns

When January records across all years are combined, January has the highest monthly total, with **92,037 layoffs**.

The highest-layoff months reported for each year are:

| Year | Month | Total Layoffs |
|---|---|---:|
| 2020 | April | 26,710 |
| 2020 | May | 25,804 |
| 2021 | January | 6,813 |
| 2021 | June | 2,434 |
| 2021 | November | 2,070 |
| 2022 | November | 53,451 |
| 2022 | June | 17,394 |
| 2022 | July | 16,223 |
| 2023 | January | 84,714 |
| 2023 | February | 36,493 |

The monthly results show that layoff activity was not evenly distributed throughout the period. In particular, January 2023 and November 2022 stand out in the reported monthly figures.

### 6.5 Company Stage Analysis

- Post-IPO companies recorded the highest total layoffs, accounting for **204,132 job losses**.
- The correlation analysis revealed a **high correlation between company stage and total layoffs**, indicating a strong association between the two variables.
- This suggests that layoff patterns vary considerably across different stages of company development.

## 7. Caveats and Assumptions

- **Dataset Coverage:** The analysis reflects the records available in the selected Kaggle dataset and does not necessarily represent every layoff event during the period.
- **Missing Values:** Some records may not contain layoff counts, layoff percentages, dates, industries, company stages, or funding values. Aggregate functions such as `SUM()` and `AVG()` ignore NULL values.
- **Record-level vs. Company-level Measures:** A company may appear in multiple records. Total layoffs by company combine its recorded events; they do not represent a single layoff event.
- **Layoff Percentages:** The percentage field is stored as a decimal, where `1` represents 100%. A reported 100% layoff does not independently verify the company's subsequent operating status.
- **Workforce Size:** The dataset does not provide a consistent employee headcount for every company. Therefore, total layoffs cannot be used to compare the relative workforce impact across companies without additional data.
