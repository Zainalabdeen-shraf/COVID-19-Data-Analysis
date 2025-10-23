Select * 
From PortfolioProject..CovidDeaths

Select * 
From PortfolioProject..CovidVaccinations

Select *
From PortfolioProject..CovidDeaths
Where continent IS NOT NULL
Order BY 3,4

-- Show That Most Important Culomn  
Select location, date,total_cases ,new_cases, total_deaths, population
From PortfolioProject..CovidDeaths
Where continent IS NOT NULL
Order BY 1,2


--Looking For that total deaths VS total Cases In Yemen
Select location, date,total_cases , total_deaths, (total_deaths/total_cases)* 100 as DeathPercentage
From PortfolioProject..CovidDeaths
Where location like '%YEMEN%'
and continent IS NOT NULL
Order BY 1,2

-- Looking for the total Cases VS Population that mean how the percentage of that people who have got covid from all population of that country Yemen
Select location, date,total_cases , population, (total_cases/population)* 100 as PopulationPercentageInfections
From PortfolioProject..CovidDeaths
Where continent IS NOT NULL
and location like '%Yemen%'
Order BY 1,2

-- Looking at Countries for the Highest Infection Rate Compare Population
Select location, population ,MAX(total_cases) AS HighestInfectionCount,MAX(total_cases/population)*100 as HighestPopulationPercentageInfection 
From PortfolioProject..CovidDeaths
--Where continent IS NOT NULL
--and location like '%Yemen%'
Group By location, population
Order BY HighestPopulationPercentageInfection Desc

--Showing Countries with Highest Death Count per population
SELECT location ,MAX(CAST(total_deaths AS int)) AS HighestTotalDeathsCount
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
--and  location like '%YEMEN%'
GROUP BY location
ORDER BY HighestTotalDeathsCount DESC


SELECT location ,MAX(total_deaths) AS HighestTotalDeathsCount
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
--and location like '%YEMEN%'
GROUP BY location
ORDER BY HighestTotalDeathsCount DESC


Select *
From PortfolioProject..CovidDeaths
Where total_cases IS NULL OR total_deaths IS NULL


Select *
From PortfolioProject..CovidDeaths
Where location IN ('International','World',
					'income','Upper','Lower','Europe','Asia','North America'
					, 'South America', 'Middle East','Africa','Oceania')


Select Distinct location, continent
INTO PortfolioProject..Countries
From PortfolioProject..CovidDeaths
Where continent is not null
and location IN ('International','World',
					'income','Upper','Lower','Europe','Europrean Union','Asia','North America'
					, 'South America', 'Middle East','Africa','Oceania')




Select *
From PortfolioProject..CovidDeaths
Where continent IS null
OR location IS null
