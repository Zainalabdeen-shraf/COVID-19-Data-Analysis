

Select *
From PortfolioProject..CovidDeaths
ORDER BY date DESC

Select Top 20 iso_code, location, date, population, total_cases, total_deaths
From PortfolioProject..CovidDeaths
ORDER BY date DESC


Select Top 20 iso_code, location, date, total_vaccinations,people_vaccinated , new_vaccinations
From PortfolioProject..CovidVaccinations
ORDER BY date DESC


-- The First Things Let's Create Table To Make It Show The Culomn Detail And Give Us Vission To What Will Be Our Culomns that work on there
IF
OBJECT_ID('PortfolioProject..Culomns_Metadata','U') Is Not Null
	DROP TABLE
	PortfolioProject..Culomns_Metadata;

CREATE TABLE 
PortfolioProject..Culomns_Metadata (
	Table_Name NVARCHAR(100),

	Column_Name NVARCHAR(100),
	Data_Type NVARCHAR(100),
	Null_Percent Float,
	Unique_Value INT,
	Priority NVARCHAR(100),
);

-- Now Let's Do That showing which culomns Is High Priority To Be First Study For Cleaning And Analysis With Do That Showing Rate For Each Culomn In Table Culomns_Medtadata To Show Null percent And Unique Value Percent And Priority For Each Culumns

USE PortfolioProject;
GO
DECLARE @TableName NVARCHAR(100);
DECLARE @SQL NVARCHAR(MAX);

-- جدول أسماء الجداول المراد تحليلها
DECLARE @TablesToProfile TABLE (TableName NVARCHAR(100));
INSERT INTO @TablesToProfile VALUES ('CovidDeaths'), ('CovidVaccinations');

DECLARE @CurrentTable NVARCHAR(100);

DECLARE TableCursor CURSOR FOR
SELECT TableName FROM @TablesToProfile;

OPEN TableCursor;
FETCH NEXT FROM TableCursor INTO @CurrentTable;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- توليد كود ديناميكي لكل عمود باستخدام FOR XML PATH لتجاوز حد 8000 بايت
    SELECT @SQL = (
        SELECT
        '
        INSERT INTO PortfolioProject..Culomns_Metadata
        SELECT
            ''' + @CurrentTable + ''' AS Table_Name,
            ''' + c.name + ''' AS Column_Name,
            ''' + t.name + ''' AS Data_Type,
            100.0 * SUM(CASE WHEN [' + c.name + '] IS NULL THEN 1 ELSE 0 END)/COUNT(*) AS Null_Percent,
            COUNT(DISTINCT [' + c.name + ']) AS Unique_Values,
            CASE
                WHEN ''' + c.name + ''' IN (''iso_code'', ''location'', ''date'') THEN ''High''
                WHEN 100.0 * SUM(CASE WHEN [' + c.name + '] IS NULL THEN 1 ELSE 0 END)/COUNT(*) >= 80 THEN ''Low''
                WHEN 100.0 * SUM(CASE WHEN [' + c.name + '] IS NULL THEN 1 ELSE 0 END)/COUNT(*) >= 30 THEN ''Medium''
                ELSE ''High''
            END AS Priority
        FROM PortfolioProject..' + @CurrentTable + ';
        '
        FROM sys.columns c
        JOIN sys.types t ON c.user_type_id = t.user_type_id
        WHERE c.object_id = OBJECT_ID('PortfolioProject..' + @CurrentTable)
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)');  -- تحويل LOB إلى NVARCHAR(MAX)

    -- تنفيذ الاستعلام الديناميكي
    EXEC sp_executesql @SQL;

    FETCH NEXT FROM TableCursor INTO @CurrentTable;
END

CLOSE TableCursor;
DEALLOCATE TableCursor;


Select * 
From PortfolioProject..Culomns_Metadata

-- Verify All Table And That Schema Is Already Exists

Select TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME IN ('CovidDeaths', 'CovidVaccinations')

--1-Step--Let's Extract that Columns were the proirity is high and order it be null_percenet, data_type and unique_value 
Select Column_Name, Data_Type, Null_Percent, Unique_Value
From dbo.Culomns_Metadata
Where Table_Name = 'CovidDeaths' And Priority = 'High'
ORDER BY Null_Percent DESC, Unique_Value ASC, Data_Type


Select Column_Name, Data_Type, Null_Percent, Unique_Value
From dbo.Culomns_Metadata
Where Table_Name = 'CovidVaccinations' And Priority = 'High'
ORDER BY Null_Percent DESC, Unique_Value ASC, Data_Type

 /* Table : Columns_Selected
 PURPOSE : Stores selected high-priority column names per table for tracking, documentation, and reproducibility.
 This Table does Not contain actual data, only metadata about selection.
 */
IF OBJECT_ID('dbo.Columns_Selected', 'U')
IS NULL
BEGIN
	CREATE TABLE dbo.Columns_Selected(
		Table_Name SYSNAME NOT NULL,
		Column_Name SYSNAME NOT NULL,
		SelectedAt DATETIME DEFAULT GETDATE()
	);
END;

/* INSERT: Populate Columns_Selected with high-priority columns from CovidDeaths and CovidVaccinations.
This is purely metadata for documentation and reproducibility
*/

INSERT INTO dbo.Columns_Selected(Table_Name, Column_Name)
Values
('CovidDeaths','iso_code'),
('CovidDeaths','location'),
('CovidDeaths','continent'),
('CovidDeaths','date'),
('CovidDeaths','total_cases'),
('CovidDeaths','new_cases'),
('CovidDeaths','total_deaths'),
('CovidDeaths','new_deaths'),
('CovidDeaths','total_cases_per_million'),
('CovidDeaths','total_deaths_per_million'),
('CovidDeaths','new_cases_per_million'),
('CovidDeaths','population'),
('CovidVaccinations','population_density'),
('CovidVaccinations','median_age'),
('CovidVaccinations','gdp_per_capita'),
('CovidVaccinations','hospital_beds_per_thousand'),
('CovidVaccinations','total_vaccinations'),
('CovidVaccinations','people_vaccinated'),
('CovidVaccinations','people_fully_vaccinated'),
('CovidVaccinations','new_vaccinations'),
('CovidVaccinations','people_vaccinated_per_hundred'),
('CovidVaccinations','people_fully_vaccinated_per_hundred')


/*
TABLE: Columns_Selected_Full
PURPOSE: Consolidates all high-priority columns from CovidDeaths and CovidVaccinations
for comprehensive data analysis, cleaning, and visualization.
This table preserves original data integrity while allowing EDA,
data cleaning, and transformation without altering source tables.

CREATED_BY: Data Analysis Team
CREATED_ON: 2025-10-17
NOTES:
- All columns marked High priority are included.
- LEFT JOIN ensures all CovidDeaths records are preserved.
- Ready for further exploratory data analysis (EDA), missing values inspection,
  outlier detection, and time series analysis.
*/

IF OBJECT_ID('dbo.Columns_Selected_Full', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Columns_Selected_Full (
        iso_code SYSNAME NOT NULL,                     -- Unique country ISO code
        location NVARCHAR(255) NOT NULL,              -- Country/region name
        continent NVARCHAR(255) NULL,                 -- Continent
        date DATETIME NOT NULL,                        -- Observation date
        total_cases FLOAT NULL,                        -- Cumulative cases
        new_cases FLOAT NULL,                          -- Daily new cases
        total_deaths FLOAT NULL,                       -- Cumulative deaths
        new_deaths FLOAT NULL,                         -- Daily new deaths
        total_cases_per_million FLOAT NULL,           -- Cases per million
        total_deaths_per_million FLOAT NULL,          -- Deaths per million
        new_cases_per_million FLOAT NULL,             -- Daily new cases per million
        population FLOAT NULL,                         -- Population
        population_density FLOAT NULL,                -- Population density
        median_age FLOAT NULL,                         -- Median age
        gdp_per_capita FLOAT NULL,                     -- GDP per capita
        hospital_beds_per_thousand FLOAT NULL,       -- Health infrastructure
        total_vaccinations FLOAT NULL,               -- Total vaccinations
        people_vaccinated FLOAT NULL,                -- People with at least one dose
        people_fully_vaccinated FLOAT NULL,          -- People fully vaccinated
        new_vaccinations FLOAT NULL,                 -- Daily vaccinations
        people_vaccinated_per_hundred FLOAT NULL,   -- Vaccination percentage
        people_fully_vaccinated_per_hundred FLOAT NULL -- Fully vaccinated percentage
    );
END;



/*
INSERT INTO Columns_Selected_Full
DESCRIPTION:
- Populates the consolidated table with selected high-priority columns
  from CovidDeaths (d) and CovidVaccinations (v).
- LEFT JOIN preserves all CovidDeaths rows even if vaccination data is missing.
- Ensures a single table for all EDA, cleaning, and downstream analysis.
*/

INSERT INTO dbo.Columns_Selected_Full (
    iso_code, location, continent, date,
    total_cases, new_cases, total_deaths, new_deaths,
    total_cases_per_million, total_deaths_per_million, new_cases_per_million,
    population, population_density, median_age, gdp_per_capita, hospital_beds_per_thousand,
    total_vaccinations, people_vaccinated, people_fully_vaccinated, new_vaccinations,
    people_vaccinated_per_hundred, people_fully_vaccinated_per_hundred
)
SELECT
    d.iso_code,
    d.location,
    d.continent,
    d.date,
    d.total_cases,
    d.new_cases,
    d.total_deaths,
    d.new_deaths,
    d.total_cases_per_million,
    d.total_deaths_per_million,
    d.new_cases_per_million,
    d.population,
    v.population_density,
    v.median_age,
    v.gdp_per_capita,
    v.hospital_beds_per_thousand,
    v.total_vaccinations,
    v.people_vaccinated,
    v.people_fully_vaccinated,
    v.new_vaccinations,
    v.people_vaccinated_per_hundred,
    v.people_fully_vaccinated_per_hundred
FROM dbo.CovidDeaths d
LEFT JOIN dbo.CovidVaccinations v
    ON d.iso_code = v.iso_code
    AND d.date = v.date;



/*
VALIDATION CHECKS:
1. Total number of rows should match CovidDeaths row count.
2. Key columns (iso_code, location, date) must have minimal or zero NULLs.
3. Sample top 10 rows checked for correctness.
*/

-- 1. Total rows
SELECT COUNT(*) AS TotalRows FROM dbo.Columns_Selected_Full;

-- 2. Null checks on key columns
SELECT
    SUM(CASE WHEN iso_code IS NULL THEN 1 ELSE 0 END) AS Null_iso_code,
    SUM(CASE WHEN location IS NULL THEN 1 ELSE 0 END) AS Null_location,
    SUM(CASE WHEN date IS NULL THEN 1 ELSE 0 END) AS Null_date
FROM dbo.Columns_Selected_Full;

-- 3. Sample output
SELECT TOP 10 *
FROM dbo.Columns_Selected_Full
ORDER BY date DESC;





/*
--THIS Scripts Create A Random sample 10% from the Columns_Selected_Full table for EDA analysis
-- the purpose is to perform faster exploratory analysis without loading the full dataset.
*/

-- Step 1 is to first see if there an existing table of that Columns_Sample_EDA

IF OBJECT_ID('dbo.Columns_Sample_EDA','U') IS NOT NULL
DROP TABLE dbo.Columns_Sample_EDA

-- Step 2 create random 10% sample from Columns_Selected_Full to create that 10% of that data into new table Columns_Sample_EDA with row_number

WITH Numbered AS ( 
		Select *, ROW_NUMBER() OVER (
				Order BY NEWID()) AS rn
	From   dbo.Columns_Selected_Full
)
Select * 
INTO Columns_Sample_EDA
From Numbered
WHERE rn <= 0.10 * (Select COUNT(*) 
FROM dbo.Columns_Selected_Full
);


--Step 3 : Verify sample size vs. full dataset
-- first chech total rows in the full dataset
Select COUNT(*) AS Total_Rows_Full
From dbo.Columns_Selected_Full;
-- Second check rows in the sample dataset
-- first chech total rows in the full dataset
Select COUNT(*) AS Total_Rows_Sample
From dbo.Columns_Sample_EDA

--NOW that step 3 in that query is already have the 10% rows  so let's preview it in this syntax or query
SELECT TOP 10 *
FROM dbo.Columns_Sample_EDA
ORDER BY date desc


--Step 4 After We already take sampling of that rows now let's check missing values for key columns
-- the purpose is to now  columns that need the cleaning or the imputing later with focus on that basic or main columns 
-- -- this script is with out dynamic way to show all that in one scripts this for show just null count by-hand column by columns
--Select 
--SUM(CASE WHEN iso_code IS NULL THEN 1 ELSE 0 END) AS Null_iso_code,			 ---- the results of the Null_iso_code  is 0
--SUM(CASE WHEN location IS NULL THEN 1 ELSE 0 END) AS Null_location,			 ---- the results of the Null_location  is 0
--SUM(CASE WHEN date IS NULL THEN 1 ELSE 0 END) AS Null_date,					 ---- the results of the  Null_date  is 0
--SUM(CASE WHEN total_cases IS NULL THEN 1 ELSE 0 END) AS Null_total_cases,	 ---- the results of the Null_total_cases  is 214
--SUM(CASE WHEN total_deaths IS NULL THEN 1 ELSE 0 END) AS Null_total_deaths   ---- the results of the Null_total_deaths   is 1196
--FROM dbo.Columns_Sample_EDA


/*
STEP: Check Missing Values for EDA
PURPOSE: Dynamically evaluate nulls for all high-priority columns in sample table Columns_Sample_EDA.
OUTPUT: Directly shows ColumnName, TotalRows, NullCount, NullPercent, NullCategory, Flag.
NOTES:
- NullCategory: High (>=10%), Medium (5-10%), Low (<5%)
- Flag: 'Clean Needed' for columns with High nulls
- Results documented as comments for professional traceability without extra log tables
ColumnName                          TotalRow   nullcount  NullPercent NullCategory  Flag
iso_code								8517	0				0.00	Low			NULL
location								8517	0				0.00	Low			NULL
continent								8517	439				5.15	Medium		NULL
date									8517	0				0.00	Low			NULL
total_cases								8517	214				2.51	Low			NULL
new_cases								8517	215				2.52	Low			NULL
total_deaths							8517	1196			14.04	High		Clean Needed
new_deaths								8517	1177			13.82	High		Clean Needed
total_cases_per_million					8517	269				3.16	Low			NULL
total_deaths_per_million				8517	1248			14.65	High		Clean Needed
new_cases_per_million					8517	270				3.17	Low			NULL
population								8517	65				0.76	Low			NULL
population_density						8517	636				7.47	Medium		NULL
median_age								8517	873				10.25	High		Clean Needed
gdp_per_capita							8517	824				9.67	Medium		NULL
hospital_beds_per_thousand				8517	1420			16.67	High		Clean Needed
total_vaccinations						8517	7551			88.66	High		Clean Needed
people_vaccinated						8517	7609			89.34	High		Clean Needed
people_fully_vaccinated					8517	7832			91.96	High		Clean Needed
new_vaccinations						8517	7697			90.37	High		Clean Needed
people_vaccinated_per_hundred			8517	7609			89.34	High		Clean Needed
people_fully_vaccinated_per_hundred		8517	7832			91.96	High		Clean Needed
rn	8517	0	0.00	Low	NULL
*/

DECLARE @Schema NVARCHAR(128) = 'dbo';
DECLARE @Table NVARCHAR(128) = 'Columns_Sample_EDA';
DECLARE @sqlchecknulls NVARCHAR(MAX) = N'';

-- Build dynamic SQL using FOR XML PATH to avoid STRING_AGG limit
SELECT @sqlchecknulls = @sqlchecknulls + '
-- Column: ' + c.name + '
SELECT ''' + c.name + ''' AS ColumnName,
       COUNT(*) AS TotalRows,
       SUM(CASE WHEN ' + QUOTENAME(c.name) + ' IS NULL THEN 1 ELSE 0 END) AS NullCount,
       CAST(100.0 * SUM(CASE WHEN ' + QUOTENAME(c.name) + ' IS NULL THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(6,2)) AS NullPercent,
       CASE
           WHEN CAST(100.0 * SUM(CASE WHEN ' + QUOTENAME(c.name) + ' IS NULL THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(6,2)) >= 10 THEN ''High''
           WHEN CAST(100.0 * SUM(CASE WHEN ' + QUOTENAME(c.name) + ' IS NULL THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(6,2)) >= 5 THEN ''Medium''
           ELSE ''Low''
       END AS NullCategory,
       CASE
           WHEN CAST(100.0 * SUM(CASE WHEN ' + QUOTENAME(c.name) + ' IS NULL THEN 1 ELSE 0 END)/COUNT(*) AS DECIMAL(6,2)) >= 10 THEN ''Clean Needed''
           ELSE NULL
       END AS Flag
FROM ' + QUOTENAME(@Schema) + '.' + QUOTENAME(@Table) + '
UNION ALL
'
FROM sys.columns c
WHERE c.object_id = OBJECT_ID(QUOTENAME(@Schema) + '.' + QUOTENAME(@Table));

-- Remove last UNION ALL
SET @sqlchecknulls = LEFT(@sqlchecknulls, LEN(@sqlchecknulls)-10);

-- Execute dynamic SQL
EXEC sp_executesql @sqlchecknulls;

/*
STEP: Dynamic Summary Statistics for Columns_Sample_EDA
PURPOSE: Generate descriptive statistics for numeric, categorical, and datetime columns.
USAGE: Run once to inspect all columns in one go during EDA.
NOTE:
- Numeric: Min, Max, Avg, StdDev, Median
- Categorical (nvarchar): Distinct count, Sample values
- Datetime: Min, Max, Count
*/

DECLARE @SchemaNum NVARCHAR(128) = 'dbo';
DECLARE @TableNum NVARCHAR(128) = 'Columns_Sample_EDA';
DECLARE @sqlNum NVARCHAR(MAX) = N'';


SELECT @sqlNum = @sqlNum + '
-- Column: ' + c.name + ', 
SELECT ''' + c.name + ''' AS ColumnName,
       MIN(' + QUOTENAME(c.name) + ') AS MinValue,
       MAX(' + QUOTENAME(c.name) + ') AS MaxValue,
       AVG(' + QUOTENAME(c.name) + ') AS AvgValue,
       STDEV(' + QUOTENAME(c.name) + ') AS StdDevValue,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ' + QUOTENAME(c.name) + ')  OVER()  AS MedianValue 
FROM ' + QUOTENAME(@SchemaNum) + '.' + QUOTENAME(@TableNum) + '
UNION ALL'
FROM sys.columns c
WHERE c.object_id = OBJECT_ID(QUOTENAME(@SchemaNum) + '.' + QUOTENAME(@TableNum))
  AND c.name NOT IN ('location','iso_code','continent','date'); -- الأعمدة الرقمية فقط

-- إزالة آخر UNION ALL
SET @sqlNum = LEFT(@sqlNum, LEN(@sqlNum) - 10);

EXEC sp_executesql @sqlNum;



-- Step Statistics Of the Category columns

DECLARE @SchemaCat NVARCHAR(128) = 'dbo';
DECLARE @TableCat NVARCHAR(128) = 'Columns_Sample_EDA';
DECLARE @sqlCat NVARCHAR(MAX) = N'';

SELECT @sqlCat = @sqlCat + '
SELECT ''' + c.name + ''' AS ColumnName,
       COUNT(DISTINCT ' + QUOTENAME(c.name) + ') AS DistinctCount,
       STRING_AGG(' + QUOTENAME(c.name) + ', '','') AS SampleValues
FROM ' + QUOTENAME(@SchemaCat) + '.' + QUOTENAME(@TableCat) + '
UNION ALL'
FROM sys.columns c
WHERE c.object_id = OBJECT_ID(QUOTENAME(@SchemaCat) + '.' + QUOTENAME(@TableCat))
  AND c.name IN ('location','iso_code','continent'); -- الأعمدة النصية فقط

-- إزالة آخر UNION ALL
SET @sqlCat = LEFT(@sqlCat, LEN(@sqlCat) - 10);

EXEC sp_executesql @sqlCat;

SELECT
    COUNT(date) AS CountNonNull,
    MIN(date) AS MinDate,
    MAX(date) AS MaxDate
FROM dbo.Columns_Sample_EDA;