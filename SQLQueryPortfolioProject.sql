

Select * 
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 3,4

--Select * 
--FROM PortfolioProject..CovidVaccinations
--ORDER BY 3,4

Select location, date, total_cases, new_cases, total_deaths, population
From PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
Order by 1,2


-- Looking for total_cases VS total_deaths
-- shows likelihood of dying if you contract covid in your country
SELECT location, date, total_cases,total_deaths, (total_deaths/total_cases)*100 as DeathsPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location like '%YEMEN%'
--and continent IS NOT NULL
ORDER BY 1,2


--Looking in the total_cases vs population 
-- shows what percentage of population  got covid
SELECT location, date, population ,total_cases, (total_cases/population)*100 as PercentagePopulationInficted
FROM PortfolioProject..CovidDeaths
--WHERE location like '%YEMEN%'
--and continent IS NOT NULL
ORDER BY 1,2

-- Looking at Countries with Highest Infection Rate Compared to Population
SELECT location, population ,MAX(total_cases) AS HighestInfectionCount, MAX((total_cases/population))*100 as PercentagePopulationInficted
FROM PortfolioProject..CovidDeaths
--WHERE location like '%YEMEN%'
--AND continent IS NOT NULL
GROUP BY location, population
ORDER BY PercentagePopulationInficted DESC


--Showing Countries with Highest Death Count per population
SELECT location ,MAX(CAST(total_deaths AS int)) AS HighestTotalDeathsCount
FROM PortfolioProject..CovidDeaths
--WHERE location like '%YEMEN%'
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY HighestTotalDeathsCount DESC


--FROM ME
--Select location, SUM(TRY_CAST(total_cases AS bigint)) AS Total_Case_SUM, SUM(TRY_CAST(total_deaths AS bigint)) AS Total_Deaths_SUM, (SUM(TRY_CAST(total_deaths AS bigint))*100.0/SUM(TRY_CAST(total_cases AS bigint))) as PercentageOfDeaths
--From PortfolioProject..CovidDeaths
----where location like '%Yemen%'
----and continent IS NOT NULL
--Group by location
--ORDER by Total_Deaths_SUM  DESC

--FROM ME
--Select location, date, total_cases, total_deaths, (TRY_CAST(total_deaths AS bigint) *100.0/TRY_CAST(total_cases as bigint)) as PercentageOfDeaths, MAX(TRY_CAST(total_deaths as bigint))
--OVER (PARTITION BY location) AS MaxDeathsPerlocation
--From PortfolioProject..CovidDeaths
--where location like '%Yemen%'
-- and continent IS NOT NULL
--ORDER by date

--FROM ME
--Select location, SUM(TRY_CAST(total_cases AS bigint)) AS Total_Case_SUM, SUM(TRY_CAST(total_deaths AS bigint)) AS Total_Deaths_SUM,
--(SUM(TRY_CAST(total_deaths AS bigint))*100.0/SUM(TRY_CAST(total_cases AS bigint))) as PercentageOfDeaths,
--RANK() OVER (ORDER BY SUM(TRY_CAST(total_deaths AS bigint))DESC) as RankByDeaths,
--RANK() OVER (ORDER BY SUM(TRY_CAST(total_deaths AS bigint))*100.0 /SUM(TRY_CAST(total_cases as bigint))DESC) as RankByDeathsPercentage,
--RANK() OVER (ORDER BY SUM(TRY_CAST(total_cases AS bigint))DESC) as RankByCases
--From PortfolioProject..CovidDeaths
----where location like '%Yemen%'
----and continent IS NOT NULL
--Group by location
--ORDER by RankByDeaths



--BREAKING	THING DOWN BY CONTINENT
SELECT continent, Max(CAST(total_deaths as int)) as HighestTotalDeathsCount
FROM PortfolioProject..CovidDeaths
--WHERE location like '%YEMEN%'
where continent is not null
GROUP BY continent
ORDER BY HighestTotalDeathsCount DESC

--GLOBAL NUMBER
SELECT  SUM(new_cases) as total_cases, SUM(CAST(new_deaths as int)) as total_deaths,
SUM(CAST(new_deaths as int))/SUM(New_Cases)*100 as DeathPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location like '%YEMEN%'
WHERE continent is not null
--GROUP BY date
ORDER BY 1,2



--Looking at Total Population VS  Vaccinations
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(INT,vac.new_vaccinations)) OVER (PARTITION BY dea.Location Order by dea.location,
   dea.Date) as RollingPeopleVaccinated 
--,(RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent is not null
ORDER BY 2,3


-- USING CTE

With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations as int)) OVER (Partition by dea.Location 
Order by dea.location,dea.Date) as RollingPeopleVaccinated 
   --,(RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order BY 2,3
)
Select * , (RollingPeopleVaccinated/Population)*100
From PopvsVac


-- do that PopvsVac BY temp table instead of cte
DROP Table if exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

INSERT INTO #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location
	Order by dea.location, dea.Date) as RollingPeopleVaccinated
From PortfolioProject..CovidDeaths  dea
JOIN PortfolioProject..CovidVaccinations  vac
	ON dea.location = vac.location
	and dea.date = vac.date
--Where dea.continent is not null
--Order by 2,3

Select * , (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated



--CREATE VIEW TO STORE DATA FOR USING IT IN VISUALIZATION IN TABLEAU OR IN POWER BI

CREATE View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(CONVERT(int, vac.new_vaccinations)) OVER (Partition by dea.location 
Order by dea.location,dea.date) as RollingPeopleVaccinated
From PortfolioProject..CovidDeaths as dea
JOIN PortfolioProject..CovidVaccinations as vac
	on dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null

Select *
From PercentPopulationVaccinated
