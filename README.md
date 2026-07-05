# COVID-19 Data Analysis

This repository contains a SQL-based exploration and preparation workflow for COVID-19 datasets, focused on understanding, cleaning, and structuring the data before moving into deeper Exploratory Data Analysis (EDA) and visualization.

The project is designed to help analyze two major data sources:
- COVID deaths data
- COVID vaccination data

The workflow includes profiling the data, identifying missing values, selecting high-priority columns, joining tables, and generating a reduced sample dataset for faster analysis.

---

## Overview

This project aims to:
- inspect the structure of COVID-19 datasets
- understand the main variables and their quality
- identify missing values and data gaps
- prepare a consolidated table for further analysis
- create a smaller sample dataset for quick EDA

---

## Project Goals

The main objectives of this repository are to:
1. Explore and understand the raw COVID-19 datasets.
2. Profile columns for null percentages and uniqueness.
3. Select the most relevant variables for analysis.
4. Combine death and vaccination data into a unified analytical table.
5. Prepare a sampled dataset to support rapid exploratory analysis.

---

## Files in This Repository

- [CovidQuery.sql](CovidQuery.sql)  
  Contains SQL queries for initial exploration of the COVID datasets, including basic filtering, grouping, and descriptive checks.

- [CovidQueryForEDA.sql](CovidQueryForEDA.sql)  
  Contains the more advanced SQL workflow for EDA preparation, including:
  - metadata profiling
  - priority-based column selection
  - creation of consolidated tables
  - random sampling for EDA
  - missing value analysis
  - basic descriptive statistics

- [CovidDeaths.xlsx](CovidDeaths.xlsx)  
  Source Excel file containing COVID death-related data.

- [CovidVaccinations.xlsx](CovidVaccinations.xlsx)  
  Source Excel file containing COVID vaccination-related data.

---

## What This Project Does

### 1. Data Exploration
The SQL scripts inspect the raw tables and provide an initial understanding of the available columns, observed trends, and potential data quality issues.

### 2. Metadata Profiling
The project generates metadata about each column, such as:
- column name
- data type
- null percentage
- unique values
- priority level

### 3. Column Selection
High-priority columns are selected for downstream analysis, especially those related to:
- cases
- deaths
- population
- vaccinations
- health and demographic indicators

### 4. Consolidated Analysis Table
The death and vaccination datasets are joined into a single table to simplify analysis and avoid working with multiple separate sources.

### 5. EDA Sample Dataset
A random 10% sample is created from the consolidated data to support faster analysis while preserving a representative dataset.

### 6. Missing Value Review
The workflow identifies columns with high null percentages so that cleaning or imputation can be planned later.

---

## Technologies Used

- SQL Server / T-SQL
- SQL Server Management Studio (SSMS) or similar SQL client
- Microsoft Excel for source data files
- Git and GitHub for version control

---

## Prerequisites

Before running the scripts, make sure you have:
- a SQL Server instance available
- a database named PortfolioProject
- the Excel files imported into tables named:
  - CovidDeaths
  - CovidVaccinations

---

## How to Use This Project

1. Create a database named PortfolioProject.
2. Import the Excel files into SQL Server.
3. Run the queries in [CovidQuery.sql](CovidQuery.sql) to inspect the datasets.
4. Run the queries in [CovidQueryForEDA.sql](CovidQueryForEDA.sql) to create metadata tables, consolidate data, and generate the EDA sample.
5. Use the prepared tables for further analysis, reporting, or visualization.

---

## Expected Output

After running the SQL workflow, the project prepares:
- a profiling metadata table
- a selected-column tracking table
- a consolidated analysis table
- a sampled EDA table
- a missing-value summary for key columns

---

## Data Source

The data used in this project is based on publicly available COVID-19 datasets, including information from:
- COVID deaths
- COVID vaccinations
- population-related and health-related indicators

A common reference source is Our World in Data.

---

## Current Status

This repository is currently in the SQL preparation and exploratory analysis phase.

Next steps may include:
- Python-based EDA
- visualizations with Pandas, Matplotlib, and Seaborn
- dashboards or reports
- statistical analysis and insights generation

---

## Author

Zain-Alabdeen Sharaf

GitHub: https://github.com/Zainalabdeen-shraf

---

## License

This project is open-source and can be used for educational and analytical purposes.
