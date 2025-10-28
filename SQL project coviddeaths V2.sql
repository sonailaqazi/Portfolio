---- importing dataset into SQL ----

USE portfolioproject;

create table covid_deaths 
(
iso_code varchar(255),
continent varchar(255),
location varchar(255),
date DATE,
population bigint,
total_cases INT,
new_cases INT,
new_cases_smoothed varchar(255),
total_deaths INT,
new_deaths INT,
new_deaths_smoothed double,
total_cases_per_million double,
new_cases_per_million double,
new_cases_smoothed_per_million double,
total_deaths_per_million double,
new_deaths_per_million double,
new_deaths_smoothed_per_million double,
reproduction_rate double,
icu_patients INT,
icu_patients_per_million double,
hosp_patients INT,
hosp_patients_per_million double,
weekly_icu_admissions double,
weekly_icu_admissions_per_million double,
weekly_hosp_admissions double,
weekly_hosp_admissions_per_million double,
total_tests INT,
total_tests_per_thousand double,
new_tests_per_thousand double,
new_tests_smoothed double,
new_tests_smoothed_per_thousand double,
positive_rate double,
tests_per_case double,
tests_units	VARCHAR (255),
total_vaccinations INT,
people_vaccinated INT,
people_fully_vaccinated INT,
new_vaccinations INT,
new_vaccinations_smoothed INT,
total_vaccinations_per_hundred double,
people_vaccinated_per_hundred double,
people_fully_vaccinated_per_hundred double,
new_vaccinations_smoothed_per_million INT,
stringency_index double,
population_density double,
median_age double,
aged_65_older double,
aged_70_older double,
gdp_per_capita double,
extreme_poverty double,
cardiovasc_death_rate double,
diabetes_prevalence double,
female_smokers double,
male_smokers double,
handwashing_facilities double,
hospital_beds_per_thousand double,
life_expectancy double,
human_development_index double

);

SELECT * 
FROM covid_deaths;

LOAD DATA INFILE 'CovidDeaths' INTO TABLE covid_deaths
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE 'CovidDeaths.csv' 
INTO TABLE covid_deaths

LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

USE portfolioproject; 

SELECT * 
FROM covid_deaths; 

LOAD DATA INFILE 'CovidDeaths.csv'
INTO TABLE covid_deaths 
FIELDS TERMINATED BY ','
IGNORE 1 LINES
; 

ALTER TABLE covid_deaths MODIFY COLUMN new_cases_smoothed VARCHAR(255) ;

SELECT * 
FROM covid_deaths;

ALTER TABLE covid_deaths MODIFY COLUMN population bigint ;

LOAD DATA INFILE 'CovidDeaths.csv'
INTO TABLE covid_deaths 
FIELDS TERMINATED BY ','
IGNORE 1 LINES
; 

SELECT *
FROM covid_deaths ;

create table covid_vaccinations 
(
iso_code varchar(255),
continent varchar(255),
location varchar(255),
date DATE,
new_tests INT, 
total_tests BIGINT,
total_tests_per_thousand DOUBLE,
new_tests_per_thousand DOUBLE,
new_tests_smoothed INT,
new_tests_smoothed_per_thousand DOUBLE,
positive_rate DOUBLE,
tests_per_case DOUBLE, 
tests_units varchar(255),
total_vaccinations bigint,
people_vaccinated bigint,
people_fully_vaccinated bigint,
new_vaccinations bigint,
new_vaccinations_smoothed bigint,
total_vaccinations_per_hundred double,
people_vaccinated_per_hundred double,
people_fully_vaccinated_per_hundred double,
new_vaccinations_smoothed_per_million bigint,
stringency_index double,
population_density double,
median_age double,
aged_65_older double,
aged_70_older double,
gdp_per_capita double,
extreme_poverty double,
cardiovasc_death_rate double,
diabetes_prevalence double, 
female_smokers double, 
male_smokers double, 
handwashing_facilities double,
hospital_beds_per_thousand double, 
life_expectancy double, 
human_development_index double

);

SELECT * 
FROM covid_vaccinations;

LOAD DATA INFILE 'CovidVaccinations.csv' 
INTO TABLE covid_vaccinations
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

SELECT * 
FROM covid_vaccinations
ORDER BY 3,4 ;

--- Data Exploration ---

SELECT location, date, total_cases, new_cases, total_deaths, population 
FROM covid_deaths
ORDER BY 1,2 ; 

--- looking at Total Cases VS Total Deaths ---
--- shows the likelihood of death upon COVID infection ---

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
FROM covid_deaths
WHERE location like '%Germany%'
ORDER BY 1,2 ; 

--- looking at Total Cases VS Population ---
--- Shows what percentage of population got COVID ---


SELECT location, date, population, total_cases, (total_cases/population)*100 as DeathPercentage
FROM covid_deaths
WHERE location like '%Germany%'
ORDER BY 1,2 ; 

--- countries with highest infection rates compared to population ---

SELECT location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as 
PercentPopulationInfected
FROM covid_deaths
-- WHERE location like '%Germany%'
Group by location, population
ORDER BY PercentPopulationInfected desc ; 

--- countries with Highest Death Count per Population 

SELECT location, MAX(total_deaths) as TotalDeathCount
FROM covid_deaths
-- WHERE location like '%Germany%'
WHERE continent is not NULL 
Group by location
ORDER BY TotalDeathCount desc ; 

--- exploration by continent

SELECT continent, MAX(total_deaths) as TotalDeathCount
FROM covid_deaths
-- WHERE location like '%Germany%'
WHERE continent is not null
Group by continent
ORDER BY TotalDeathCount desc ; 

--- exploration globally

SELECT date, SUM(new_cases) as total_cases, SUM(total_deaths) as total_deaths, (SUM(total_deaths)/SUM(new_cases))*100 as DeathPercentage
FROM covid_deaths
-- WHERE location like '%Germany%'
WHERE continent is not null
GROUP BY date
ORDER BY 1,2 ; 

--- Total Population VS Vaccinations

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
FROM covid_deaths dea
JOIN	covid_vaccinations vac
 ON dea.location = vac.location
 AND dea.date = vac.date
 WHERE dea.continent != '0'
 ORDER BY 2,3
;

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) over (Partition by dea.location ORDER BY dea.location,
dea.date) AS RollingPeopleVaccinated 
FROM covid_deaths dea
JOIN	covid_vaccinations vac
 ON dea.location = vac.location
 AND dea.date = vac.date
 WHERE dea.continent != '0'
 ORDER BY 2,3
;


--- USE CTE 

With PopVSVac (Continent, Location, Date, Population, new_vaccinations, RollingPeopleVaccinated)
AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) over (Partition by dea.location ORDER BY dea.location,
dea.date) AS RollingPeopleVaccinated 
FROM covid_deaths dea
JOIN	covid_vaccinations vac
 ON dea.location = vac.location
 AND dea.date = vac.date
 WHERE dea.continent != '0'
 ORDER BY 2,3 )
 SELECT * , (RollingPeopleVaccinated/Population)*100
 FROM PopVSVac
 ORDER BY Location, Date
;

-- TEMP TABLE 

DROP TABLE IF EXISTS PercentPopulationVaccinated 
;

Create Table PercentPopulationVaccinated 
(
Continent nvarchar (255),
Location nvarchar (255),
DATE datetime, 
Population numeric, 
new_vaccination numeric, 
RollingPeopleVaccinated numeric
)
;

INSERT INTO PercentPopulationVaccinated

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) over (Partition by dea.location ORDER BY dea.location,
dea.date) AS RollingPeopleVaccinated 
FROM covid_deaths dea
JOIN	covid_vaccinations vac
 ON dea.location = vac.location
 AND dea.date = vac.date
 WHERE dea.continent != '0'
-- ORDER BY 2,3 )
;

 SELECT * , (RollingPeopleVaccinated/Population)*100
 FROM PercentPopulationVaccinated
;

--- creating view to store data for later visualizations 

CREATE VIEW 
PercentPopulationVaccinated 
AS 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(vac.new_vaccinations) over (Partition by dea.location ORDER BY dea.location,
dea.date) AS RollingPeopleVaccinated 
FROM covid_deaths dea
JOIN	covid_vaccinations vac
 ON dea.location = vac.location
 AND dea.date = vac.date
 WHERE dea.continent != '0'
 -- ORDER BY 2,3 
 ;

CREATE VIEW 
globally_affected 
AS 
SELECT date, SUM(new_cases) as total_cases, SUM(total_deaths) as total_deaths, (SUM(total_deaths)/SUM(new_cases))*100 as DeathPercentage
FROM covid_deaths
-- WHERE location like '%Germany%'
WHERE continent is not null
GROUP BY date
-- ORDER BY 1,2 







