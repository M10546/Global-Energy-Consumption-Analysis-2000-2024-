SET SESSION sql_mode = (SELECT REPLACE(@@sql_mode, 'ONLY_FULL_GROUP_BY', ''));

/*Organizing the dataset,creating view by grouping, aggregation, prepping for analytics*/
CREATE VIEW global_energy AS
SELECT 
    Country, 
    Year, 
    ROUND(SUM(`Total Energy Consumption (TWh)`), 2) AS TWh, 
    ROUND(SUM(`Per Capita Energy Use (kWh)`), 2) AS kWh, 
    ROUND(AVG(`Renewable Energy Share (%)`), 2) AS RenewableShare_Percent,
    ROUND(AVG(`Fossil Fuel Dependency (%)`), 2) AS FossilFuelDependency_Percent,
    ROUND(AVG(`Industrial Energy Use (%)`), 2) AS IndustrialUse_Percent,
    ROUND(AVG(`Household Energy Use (%)`), 2) AS HouseholdUse_Percent,
    ROUND(SUM(`Carbon Emissions (Million Tons)`), 2) AS CarbonEmissions_Mt,
    ROUND(AVG(`Energy Price Index (USD/kWh)`), 2) AS USDkWh
FROM mahreen.energy AS e
GROUP BY Country, Year
ORDER BY Year ASC;

SELECT * FROM global_energy;

/*1. Determine the annual global mean proportion of renewable energy , 
distributed across all countries in the dataset, for each year available in the records(2000-2024),
in order to evaluate temporal trends in the adoption of renewable energy sources.*/
SELECT Year, 
ROUND(AVG(RenewableShare_Percent),2)  AS `Renewable Energy Share Percentage`
FROM global_energy 
GROUP BY Year 
ORDER BY Year;

/*2. Top 5 countries with highest total energy consumption in the latest year available(2024)*/
SELECT Country, Year, TWh AS `Total Energy Consumption (TWh)`
FROM global_energy
WHERE Year=2024
ORDER BY TWh DESC
LIMIT 5;

/*3. Identify the countries whose industrial energy consumption percentage is below the global average for all recorded years.*/
SELECT Country, ROUND(AVG(IndustrialUse_Percent),2) AS `Industrial Use Percentage`
FROM global_energy
GROUP BY Country
HAVING ROUND(AVG(IndustrialUse_Percent),2)<
(SELECT ROUND(AVG(IndustrialUse_Percent),2)
FROM global_energy);

/*4. List out the countries that have shown a increase in Fossil Fuel Dependency Percent over the past 10 years (2014-2024)*/
SELECT a.Country
FROM global_energy AS a
JOIN global_energy AS b
ON a.Country = b.Country
WHERE a.Year = 2014
AND b.Year = 2024
AND a.FossilFuelDependency_Percent < b.FossilFuelDependency_Percent;

/*5 Fetch record of the country and year where Energy Index reached its maximum value in the entire dataset.*/
SELECT Country, Year, USDkWh AS `Energy Index`
FROM global_energy
ORDER BY USDkWh DESC
LIMIT 1;

/*6. For each country, find consecutive years where PerCapitaEnergy_kWh has increased.*/
SELECT Country, Year, kWh, t.Next_year , t.NextYear_kWh FROM (
SELECT Country, Year,kWh,
LEAD(kWh) OVER (PARTITION BY Country ORDER BY Year) AS NextYear_kWh,
LEAD(Year) OVER (PARTITION BY Country ORDER BY Year) AS Next_year
FROM global_energy) AS t
WHERE t.NextYear_kWh > kWh;

/*7. For each country between 2004 and 2024, find the minimum and maximum household energy use percentage across all those years, 
and display it alongside each year’s value.*/
SELECT Year, Country,
HouseholdUse_Percent,
MIN(HouseholdUse_Percent) OVER(PARTITION BY Country) AS Minimum_Percent ,
MAX(HouseholdUse_Percent) OVER(PARTITION BY Country) AS Maximum_Percent
FROM global_energy
WHERE YEAR BETWEEN 2004 AND 2024
ORDER BY Year;

/*8. Compare Household Use energy percentage between consecutive years and create a column to 
display whether there has been an increase or decrease. */
SELECT t.Country, t.Year, t.NextYear, t.`Change in Household Use`
FROM(
SELECT Country, Year, HouseholdUse_Percent,
LEAD(HouseholdUse_Percent) OVER(PARTITION BY Country ORDER BY Year),
LEAD(Year) OVER(PARTITION BY Country ORDER BY Year) AS NextYear,
CASE WHEN HouseholdUse_Percent < LEAD(HouseholdUse_Percent) OVER(PARTITION BY Country ORDER BY Year)
THEN 'Increase' ELSE 'Decrease' END AS `Change in Household Use`
FROM global_energy) as t
WHERE t.Year BETWEEN 2000 AND 2023
ORDER BY Year;

/*9. Write a query to rank all countries in the year 2020 based on their percentage dependency on fossil fuels, 
with the country having the highest dependency ranked 1*/
SELECT Country , RANK() OVER(ORDER BY FossilFuelDependency_Percent DESC) AS `Fossil Fuel Consumption`
FROM global_energy
WHERE YEAR = 2020;

/*10. For each country, identify the year in which it had the lowest carbon emissions along with the emission value.*/
SELECT Year, Country, t.CarbonEmissions_Mt
FROM (SELECT Year, Country, CarbonEmissions_Mt,
RANK() OVER(PARTITION BY Country ORDER BY CarbonEmissions_Mt) AS `Rank`
FROM global_energy) as t
WHERE t.Rank = 1
ORDER BY Year;

/*11. Identify countries where per capita energy consumption increased while total energy consumption decreased in the same year.*/

SELECT  t.Year, t.Country
FROM (SELECT Country, Year, kWh, TWh,
LEAD(kWh) OVER(PARTITION BY Country ORDER BY Year) AS `i_kWh`,
LEAD (TWh) OVER (PARTITION BY Country ORDER BY Year) AS `i_TWh`
FROM global_energy) AS t
WHERE t.i_kWh > t.kWh
AND t.i_TWh < t.TWh
ORDER BY Year;

/*12. Which countries contributed to more than 50% of total emissions in the year 2015.*/

SELECT Country, Year, ROUND((`CarbonEmissions_Mt`)/(`TWh`)*100, 2) AS `Carbon Emission % per unit of total energy consumption`
FROM global_energy
WHERE Year = 2015
GROUP BY Country, Year
HAVING `Carbon Emission % per unit of total energy consumption`> 50.0
ORDER BY Year;

 /*13. Find the average energy price index (USDkWh) per country, 
 and then list only those countries where the average cost is above 0.25 USD.”*/
 
 WITH Avg_Index AS (
 SELECT Country, ROUND(AVG(USDkWh), 3) AS Average
 FROM global_energy
 GROUP BY Country)
 
 SELECT Country, Average
 FROM Avg_Index
 WHERE Average > 0.25
 ORDER BY Average DESC;





