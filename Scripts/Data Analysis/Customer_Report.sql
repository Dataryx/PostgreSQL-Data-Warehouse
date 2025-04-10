/*
===============================================================================
Customer Report
===============================================================================
Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
===============================================================================
*/

-- =============================================================================
-- Create Report: CUSTOMER_REPORT
-- =============================================================================
IF OBJECT_ID('CUSTOMER_REPORT', 'V') IS NOT NULL
    DROP VIEW CUSTOMER_REPORT;
GO

CREATE VIEW CUSTOMER_REPORT AS

WITH CTE AS(
/*---------------------------------------------------------------------------
1) Base Query: Retrieves core columns from tables
---------------------------------------------------------------------------*/
SELECT
f.ORDER_NUMBER,
f.PRODUCT_SERIAL_NO,
f.ORDER_DATE,
f.SALES_AMOUNT,
f.QUANTITY,
c.CUSTOMER_SERIAL_NO,
c.CUSTOMER_REGISTRATION_NUMBER,
CONCAT(c.FIRST_NAME, ' ', c.LAST_NAME) AS CUSTOMER_NAME,
DATEDIFF(year, c.DATE_OF_BIRTH, GETDATE()) AGE
FROM SALES f
LEFT JOIN CUSTOMERS c
ON c.CUSTOMER_SERIAL_NO = f.CUSTOMER_SERIAL_NO
WHERE ORDER_DATE IS NOT NULL)

, CTE1 AS (
/*---------------------------------------------------------------------------
2) Customer Aggregations: Summarizes key metrics at the customer level
---------------------------------------------------------------------------*/
SELECT 
	CUSTOMER_SERIAL_NO,
	CUSTOMER_REGISTRATION_NUMBER,
	CUSTOMER_NAME,
	AGE,
	COUNT(DISTINCT ORDER_NUMBER) AS TOTAL_ORDERS,
	SUM(SALES_AMOUNT) AS TOTAL_SALES,
	SUM(QUANTITY) AS TOTAL_QUANTITY,
	COUNT(DISTINCT PRODUCT_SERIAL_NO) AS TOTAL_PRODUCTS,
	MAX(ORDER_DATE) AS LAST_ORDER_DATE,
	DATEDIFF(month, MIN(ORDER_DATE), MAX(ORDER_DATE)) AS LIFE_SPAN
FROM CTE
GROUP BY 
	CUSTOMER_SERIAL_NO,
	CUSTOMER_REGISTRATION_NUMBER,
	CUSTOMER_NAME,
	AGE
)
SELECT
CUSTOMER_SERIAL_NO,
CUSTOMER_REGISTRATION_NUMBER,
CUSTOMER_NAME,
AGE,
CASE 
	 WHEN AGE < 20 THEN 'Under 20'
	 WHEN AGE between 20 and 29 THEN '20-29'
	 WHEN AGE between 30 and 39 THEN '30-39'
	 WHEN AGE between 40 and 49 THEN '40-49'
	 ELSE '50 and above'
END AS AGE_GROUP,
CASE 
    WHEN LIFE_SPAN >= 12 AND TOTAL_SALES > 5000 THEN 'VIP'
    WHEN LIFE_SPAN >= 12 AND TOTAL_SALES <= 5000 THEN 'Regular'
    ELSE 'New'
END AS CUSTOMER_SEGMENT,
LAST_ORDER_DATE,
DATEDIFF(month, LAST_ORDER_DATE, GETDATE()) AS RECENCY,
TOTAL_ORDERS,
TOTAL_SALES,
TOTAL_QUANTITY,
TOTAL_PRODUCTS
LIFE_SPAN,
-- Compuate average order value (AVO)
CASE WHEN TOTAL_SALES = 0 THEN 0
	 ELSE TOTAL_SALES / TOTAL_ORDERS
END AS AVG_ORDER_VALUE,
-- Compuate average monthly spend
CASE WHEN LIFE_SPAN = 0 THEN TOTAL_SALES
     ELSE TOTAL_SALES / LIFE_SPAN
END AS AVG_MONTHLY_SPEND
FROM CTE1