--CREATE DATABASE Car_Price_Analyisis;

USE Car_Price_Analyisis;

--CREATE TABLE Cars_Details(
--Car_Name Varchar(100),
--Year_Sale INT,
--Selling_price DECIMAL(10,2),
--Present_price DECIMAL(10,2),
--Kms_Driven INT,
--Fuel_Type VARCHAR(100),
--Seller_Type VARCHAR(100),
--Transmission VARCHAR(100),
--Owner INT);

 --BULK INSERT dbo.cars_details
 --FROM 'C:\Users\sumit\OneDrive\Desktop\Sumit\Projects\car data.csv'
 --WITH
 --   (
 --       FIRSTROW = 2,
 --       FIELDTERMINATOR = ',',
 --       ROWTERMINATOR = '0x0A',
 --       CODEPAGE = '65001'
 --   );

--Problem Statements
--Cleaning The Data For Better Visualisation

SELECT COUNT(*) FROM Cars_Details;

--Checking Null Values

SELECT
SUM(CASE WHEN Car_Name IS NULL THEN 1 ELSE 0 END) AS Car_Name,
SUM(CASE WHEN Year_Sale IS NULL THEN 1 ELSE 0 END) AS [Year],
SUM(CASE WHEN Selling_Price IS NULL THEN 1 ELSE 0 END) AS Selling_Price,
SUM(CASE WHEN Present_Price IS NULL THEN 1 ELSE 0 END) AS Present_Price,
SUM(CASE WHEN Kms_Driven IS NULL THEN 1 ELSE 0 END) AS Kms_Driven,
SUM(CASE WHEN Fuel_Type IS NULL THEN 1 ELSE 0 END) AS Fuel_Type,
SUM(CASE WHEN Seller_Type IS NULL THEN 1 ELSE 0 END) AS Seller_Type,
SUM(CASE WHEN Transmission IS NULL THEN 1 ELSE 0 END) AS Transmission,
SUM(CASE WHEN Owner IS NULL THEN 1 ELSE 0 END) AS Owner
FROM cars_details;

--Checking Blank Values

SELECT *
FROM cars_details
WHERE
LTRIM(RTRIM(Car_Name))=''
OR LTRIM(RTRIM(Fuel_Type))=''
OR LTRIM(RTRIM(Seller_Type))=''
OR LTRIM(RTRIM(Transmission))='';

--Checking Invalid Years

SELECT *
FROM cars_details
WHERE (Year_Sale) < 1990
OR (Year_Sale) > YEAR(GETDATE());

--Checking For Negative Selling Price

SELECT *
FROM cars_details
WHERE Selling_Price < 0;

--Checking Negative Present Price 

SELECT *
FROM cars_details
WHERE Present_Price < 0;

--Checking negative Kilometers

SELECT *
FROM cars_details
WHERE Kms_Driven < 0;

--Invalid Users

SELECT DISTINCT Owner
FROM cars_details
ORDER BY Owner;

--Checking Fuel Types 

SELECT DISTINCT Fuel_Type
FROM cars_details;

--Checking Seller Type

SELECT DISTINCT Seller_Type
FROM cars_details;

--Finding The Cars Which Selling Price is Higher Than Present Price

SELECT *
FROM cars_details
WHERE Selling_Price > Present_Price;

--Finding the Depriciation on Cars 

SELECT
Car_Name,
Present_Price,
Selling_Price,
(Present_Price - Selling_Price) AS Depreciation
FROM cars_details
ORDER BY Depreciation DESC;

--Finding Potential Outliers in Kilometers Driven

SELECT *
FROM cars_details
WHERE Kms_Driven >
(
    SELECT AVG(Kms_Driven) + (2 * STDEV(Kms_Driven))
    FROM cars_details
);

--Verifying Data Types

EXEC sp_help 'cars_details';

--Now We Going to Some Advance Analyising 

--Ranking Cars by Selling Price

SELECT
    Car_Name,
    Selling_Price,
    RANK() OVER(ORDER BY Selling_Price DESC) AS Price_Rank
FROM cars_details;

--Now Dence Rank Cars

SELECT
    Car_Name,
    Selling_Price,
    DENSE_RANK() OVER(ORDER BY Selling_Price DESC) AS Dense_Rank
FROM cars_details;

--Finding Row Numbers

SELECT
    ROW_NUMBER() OVER(ORDER BY Selling_Price DESC) AS RowNum,
    *
FROM cars_details;

--Finding Most Valued Car By Fuel Type

WITH CTE AS
(
SELECT *,
RANK() OVER(PARTITION BY Fuel_Type ORDER BY Selling_Price DESC) AS rk
FROM cars_details
)
SELECT *
FROM CTE
WHERE rk=1;

--Finding Cheapest Car By Fuel Type 

WITH CTE AS
(
SELECT *,
RANK() OVER(PARTITION BY Fuel_Type ORDER BY Selling_Price) rk
FROM cars_details
)
SELECT *
FROM CTE
WHERE rk=1;

--Finding Average Selling Price By year

SELECT
    Year_sale,
    AVG(Selling_Price) AvgPrice
FROM cars_details
GROUP BY Year_sale
ORDER BY Year_sale;

--Finding Cars Which Have Price Greater Than Average Price

SELECT *
FROM cars_details
WHERE Selling_Price >
(
SELECT AVG(Selling_Price)
FROM cars_details
);

--Finding Running Average of Cars

SELECT
Car_Name,
Selling_Price,
AVG(Selling_Price)
OVER(ORDER BY Selling_Price) RunningAverage
FROM cars_details;

--Finding Top 5 Most Depriciated Cars

SELECT TOP 5
Car_Name,
Present_Price,
Selling_Price,
Present_Price-Selling_Price Depreciation
FROM cars_details
ORDER BY Depreciation DESC;

--Finding Cars Highest Price by Fuel 

WITH CTE AS
(
SELECT *,
RANK() OVER
(
PARTITION BY Fuel_Type
ORDER BY Kms_Driven DESC
) rk
FROM cars_details
)
SELECT *
FROM CTE
WHERE rk=1;

--Finding Total Revenue from Car Sales

SELECT
SUM(Selling_Price) AS Total_Revenue
FROM Cars_Details;

--Finding Total Current Value of Cars

SELECT
SUM(Present_Price) AS Market_Value
FROM Cars_Details;

--Finding Average Profit

SELECT
ROUND(
AVG((Selling_Price/Present_Price)*100),2
) AS Retention_Percentage
FROM Cars_Details;

--Finding the Most Manufacturing Year

SELECT TOP 1
Year_Sale,
COUNT(*) AS TotalCars
FROM Cars_Details
GROUP BY Year_Sale
ORDER BY COUNT(*) DESC;

--Finding Revenue By Each Fuel Type

SELECT
Fuel_Type,
SUM(Selling_Price) Revenue
FROM Cars_Details
GROUP BY Fuel_Type
ORDER BY Revenue DESC;

--Dealer VS Individual

SELECT
Seller_Type,
COUNT(*) CarsSold,
SUM(Selling_Price) Revenue,
AVG(Selling_Price) AvgPrice
FROM Cars_Details
GROUP BY Seller_Type;

--Creating View For Finding Most Valued Car

CREATE VIEW vw_HighValueCars
AS
SELECT *
FROM Cars_Details
WHERE Selling_Price > 10;

--Creating view For Finding Automatic Car

CREATE VIEW vw_AutomaticCars
AS
SELECT *
FROM Cars_Details
WHERE Transmission='Automatic';

--Creating View For Finding Dealer Type Car

CREATE VIEW vw_DealerCars
AS
SELECT *
FROM Cars_Details
WHERE Seller_Type='Dealer';

--Creating a View For Fuel Type Summary

CREATE VIEW vw_FuelSummary
AS
SELECT
Fuel_Type,
COUNT(*) TotalCars,
AVG(Selling_Price) AvgPrice,
SUM(Selling_Price) Revenue
FROM Cars_Details
GROUP BY Fuel_Type;


--Creating Dashboard View

CREATE VIEW vw_Dashboard
AS
SELECT

COUNT(*) TotalCars,

SUM(Selling_Price) Revenue,

AVG(Selling_Price) AvgPrice,

AVG(Kms_Driven) AvgMileage

FROM Cars_Details;

--Creating a Stored Procedure to Get All Cars Details

CREATE PROC sp_GetAllCars
AS
BEGIN
SELECT * FROM Cars_Details;
END;

--Creating Stored Proc for Fuel Type

CREATE PROC sp_GetFuelType
@Fuel VARCHAR(20)
AS
BEGIN

SELECT *
FROM Cars_Details
WHERE Fuel_Type=@Fuel;

END;

--Creating a Store Procedure to Get All Car Statistics

CREATE PROC sp_CarStatistics
AS
BEGIN

SELECT

COUNT(*) TotalCars,

AVG(Selling_Price) AvgPrice,

MAX(Selling_Price) Highest,

MIN(Selling_Price) Lowest

FROM Cars_Details;

END;

--Creating a Store Procedure for Searching a Car

CREATE PROC sp_SearchCar
@Name VARCHAR(100)
AS
BEGIN

SELECT *
FROM Cars_Details
WHERE Car_Name LIKE '%'+@Name+'%';

END;

--Creating a Store Procedure to View Dashboard

CREATE PROC sp_Dashboard
AS
BEGIN

SELECT *
FROM vw_Dashboard;

END;

