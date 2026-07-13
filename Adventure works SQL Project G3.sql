use adventureworks;

-- Q1. getting the productname from Product table to Sales table.
select p.EnglishProductName, s.productkey, s.SalesOrderNumber, s.orderdate, s.DueDate, s.ShipDate
from sales s 
inner join product p on p.productkey = s.ProductKey;

-- Q2.getting Customerfullname from the Customer table and Unit Price from Product table to Sales table.
select concat(c.firstname, ' ' ,c.middlename,' ',c.lastname) as Customerfullname,c.CustomerKey,
p.EnglishProductName, p.productkey,
s.UnitPrice, s.SalesOrderNumber, s.orderdate, s.DueDate, s.ShipDate 
from sales s 
inner join product p on p.productkey = s.ProductKey
inner join customer c on c.CustomerKey = s.CustomerKey;

-- Q3. date functions using order date column
select distinct(orderdate),
YEAR(orderdate) AS Year,
MONTH(orderdate) AS MonthNo,
MONTHNAME(orderdate) AS MonthFullName,
CONCAT('Q', QUARTER(orderdate)) AS Quarter,
DATE_FORMAT(orderdate, '%Y-%b') AS YearMonth,
WEEKDAY(orderdate) + 1 AS WeekdayNo,
DAYNAME(orderdate) AS WeekdayName,
concat('FM',MONTH(orderdate)) as FinancialMonth,
CASE
	WHEN MONTH(orderdate) BETWEEN 4 AND 6 THEN 'FQ1'
	WHEN MONTH(orderdate) BETWEEN 7 AND 9 THEN 'FQ2'
	WHEN MONTH(orderdate) BETWEEN 10 AND 12 THEN 'FQ3'
	ELSE 'FQ4'
END AS FinancialQuarter
FROM sales
ORDER BY orderdate;

-- Q4.Calculate the Sales amount uning the columns(unit price,order quantity,unit discount)
SELECT unitprice, orderquantity, UnitPriceDiscountPct, 
(unitprice * orderquantity * (1 - UnitPriceDiscountPct)) AS SalesAmount
FROM sales;

-- Q5.Calculate the Productioncost uning the columns(unit cost ,order quantity)
SELECt ProductStandardCost, orderquantity, 
(ProductStandardCost * orderquantity) AS ProductionCost
FROM sales;

-- Q6.Calculate the profit.
SELECT  (unitprice * orderquantity * (1 - UnitPriceDiscountPct)) AS SalesAmount,
(ProductStandardCost * orderquantity) AS ProductionCost, 
round((unitprice * orderquantity * (1 - UnitPriceDiscountPct))-(ProductStandardCost * orderquantity),2) as profit
FROM sales;

-- Q7. query for month and totalsales based on year (provide the Year as filter to select a particular Year)
SELECT MONTHNAME(orderdate) AS Month, 
round(SUM(unitprice * orderquantity * (1 - UnitPriceDiscountPct)),2) AS TotalSales
FROM sales
WHERE YEAR(orderdate) = 2011 -- filter(2010 to 2014)
GROUP BY MONTH(orderdate), MONTHNAME(orderdate)
ORDER BY MONTH(orderdate);

-- Q8.yearwise Sales
SELECT YEAR(orderdate) AS Year, 
round(SUM(unitprice * orderquantity * (1 - UnitPriceDiscountPct)),2) AS TotalSales
FROM sales
GROUP BY YEAR(orderdate)
ORDER BY Year;

-- Q9. Monthwise sales
SELECT YEAR(orderdate) AS Year,
MONTH(orderdate) AS MonthNo,
MONTHNAME(orderdate) AS Month,
round(SUM(unitprice * orderquantity * (1 - IFNULL(UnitPriceDiscountPct, 0))),2) AS TotalSales
FROM sales
GROUP BY Year, MonthNo, Month
ORDER BY Year, MonthNo desc;

-- Q10.query to show Quarterwise sales
SELECT QUARTER(orderdate) AS QuarterNo, 
CONCAT('Q', QUARTER(orderdate)) AS Quarter,
round(SUM(unitprice * orderquantity * (1 - IFNULL(UnitPriceDiscountPct, 0))),2) AS TotalSales
FROM sales
GROUP BY QUARTER(orderdate), CONCAT('Q', QUARTER(orderdate))
ORDER BY QUARTER(orderdate);

-- Q11.Query to show Salesamount and Productioncost, grouping by year
SELECT YEAR(orderdate) AS Year, 
round(SUM(unitprice * orderquantity * (1 - UnitPriceDiscountPct)),2) AS SalesAmount,
round(sum(ProductStandardCost * orderquantity),2) AS ProductionCost
FROM sales
GROUP BY YEAR(orderdate)
ORDER BY Year;

-- Q12.Performance by Products, Customers, Region
-- Performance by Products
SELECT p.EnglishProductName,
round(SUM(s.unitprice * s.orderquantity * (1 - IFNULL(s.UnitPriceDiscountPct, 0))),2) AS SalesAmount,
round(sum(s.ProductStandardCost * s.orderquantity),2) AS ProductionCost,
round(SUM(s.unitprice * s.orderquantity * (1 - IFNULL(s.UnitPriceDiscountPct, 0)) - (s.ProductStandardCost * s.orderquantity)),2) AS Profit
FROM sales s 
inner join product p on p.productkey = s.productkey
GROUP BY p.EnglishProductName
ORDER BY SalesAmount DESC;

-- Performance by Customers
SELECT concat(c.firstname, ' ' ,c.middlename,' ',c.lastname) as Customerfullname,
round(SUM(s.unitprice * s.orderquantity * (1 - IFNULL(s.UnitPriceDiscountPct, 0))),2) AS SalesAmount,
round(sum(s.ProductStandardCost * s.orderquantity),2) AS ProductionCost,
round(SUM(s.unitprice * s.orderquantity * (1 - IFNULL(s.UnitPriceDiscountPct, 0)) - (s.ProductStandardCost * s.orderquantity)),2) AS Profit
FROM sales s 
inner join product p on p.productkey = s.productkey
inner join customer c on c.CustomerKey = s.CustomerKey
GROUP BY concat(c.firstname, ' ' ,c.middlename,' ',c.lastname)
ORDER BY SalesAmount DESC;

-- Performance by Region
SELECT r.SalesTerritoryRegion,
round(SUM(s.unitprice * s.orderquantity * (1 - IFNULL(s.UnitPriceDiscountPct, 0))),2) AS SalesAmount,
round(sum(s.ProductStandardCost * s.orderquantity),2) AS ProductionCost,
round(SUM(s.unitprice * s.orderquantity * (1 - IFNULL(s.UnitPriceDiscountPct, 0)) - (s.ProductStandardCost * s.orderquantity)),2) AS Profit
FROM sales s 
inner join product p on p.productkey = s.productkey
inner join salesterritory r on r.SalesTerritoryKey=s.SalesTerritoryKey
GROUP BY SalesTerritoryRegion
ORDER BY SalesAmount DESC;


