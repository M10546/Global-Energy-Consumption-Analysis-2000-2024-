# 🌍 Global Energy Analytics (2000–2024)

This project explores energy consumption, emissions, and pricing trends across multiple countries from **2000 to 2024**.
Using **MySQL**, I created a **cleaned and aggregated view (`global_energy`)** and wrote analytical queries to answer questions on global energy patterns, fossil fuel dependency, renewable energy adoption, and more.

---

## 📂 Dataset Description

The raw dataset (`energy.csv`) contains country-level records on energy consumption, renewable share, fossil fuel dependency, carbon emissions, and energy pricing.
Since raw records include duplicates and yearly breakdowns, I aggregated and organized them into a structured **SQL View**:

**Columns in `global_energy`:**

* `Country` – Name of the country
* `Year` – Record year (2000–2024)
* `TWh` – Total energy consumption (TWh)
* `kWh` – Per capita energy use (kWh)
* `RenewableShare_Percent` – % share of renewables
* `FossilFuelDependency_Percent` – % dependency on fossil fuels
* `IndustrialUse_Percent` – % of industrial use
* `HouseholdUse_Percent` – % of household use
* `CarbonEmissions_Mt` – Carbon emissions (million tons)
* `USDkWh` – Energy Price Index (USD/kWh)

---

## ⚙️ View Creation

```sql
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
FROM mahreen.energy
GROUP BY Country, Year
ORDER BY Year ASC;
```

---

## 📊 Analytical Questions & Queries

Below are the **key insights** explored:

1. **Annual global mean renewable energy share (2000–2024)**
2. **Top 5 countries with highest energy consumption in 2024**
3. **Countries with below-average industrial energy consumption**
4. **Countries where fossil fuel dependency increased (2014–2024)**
5. **Year and country with maximum energy index (USD/kWh)**
6. **Countries showing consecutive yearly increase in per capita energy use**
7. **Min & max household energy use % per country (2004–2024)**
8. **Household energy use trend between consecutive years (Increase/Decrease)**
9. **Rank countries by fossil fuel dependency in 2020**
10. **Year of lowest carbon emissions per country**
11. **Cases where per capita energy use rose while total consumption fell**
12. **Countries contributing >50% of emissions in 2015 (relative to energy use)**
13. **Countries with average energy price index above 0.25 USD/kWh**

---

## 🛠️ Skills Practiced

* SQL Aggregation (`SUM`, `AVG`, `ROUND`)
* Filtering & subqueries (`HAVING`, `WHERE`)
* Ranking & comparisons (`RANK`, `LEAD`, `LAG`)
* Common Table Expressions (CTE)
* Analytical thinking with real-world datasets

---

## 📌 Future Improvements

* Add **visualizations** (using Python, Tableau, or Power BI).
* Expand queries into **dashboards** (country-level insights).
* Compare results across continents instead of countries.

---

✨ *This project demonstrates the use of SQL for energy data analysis, highlighting renewable adoption, fossil fuel dependency, and global emission trends.*

---

Would you like me to also add a **Results/Insights section** (like sample outputs or interpretation) so your README looks even more complete for GitHub?

