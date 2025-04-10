/*
===============================================================================
Change Over Time Analysis
===============================================================================
Purpose:
    - To track trends, growth, and changes in key metrics over time.
    - For time-series analysis and identifying seasonality.
    - To measure growth or decline over specific periods.

SQL Functions Used:
    - Date Functions: DATEPART(), DATETRUNC(), FORMAT()
    - Aggregate Functions: SUM(), COUNT(), AVG()
===============================================================================
*/

-- Analyse sales performance over time
-- Quick Date Functions
SELECT
    YEAR(ORDER_DATE) AS ORDER_YEAR,
    MONTH(ORDER_DATE) AS ORDER_MONTH,
    SUM(SALES_AMOUNT) AS TOTAL_SALES,
    COUNT(DISTINCT CUSTOMER_SERIAL_NO) AS TOTAL_CUSTOMERS,
    SUM(QUANTITY) AS TOTAL_QUANTITY
FROM SALES
WHERE ORDER_DATE IS NOT NULL
GROUP BY YEAR(ORDER_DATE), MONTH(ORDER_DATE)
ORDER BY YEAR(ORDER_DATE), MONTH(ORDER_DATE);

-- DATETRUNC()
SELECT
    DATETRUNC(month, ORDER_DATE) AS ORDER_DATE,
    SUM(SALES_AMOUNT) AS TOTAL_SALES,
    COUNT(DISTINCT CUSTOMER_SERIAL_NO) AS TOTAL_CUSTOMERS,
    SUM(QUANTITY) AS TOTAL_QUANTITY
FROM SALES
WHERE ORDER_DATE IS NOT NULL
GROUP BY DATETRUNC(month, ORDER_DATE)
ORDER BY DATETRUNC(month, ORDER_DATE);

-- FORMAT()
SELECT
    FORMAT(ORDER_DATE, 'yyyy-MMM') AS ORDER_DATE,
    SUM(SALES_AMOUNT) AS TOTAL_SALES,
    COUNT(DISTINCT CUSTOMER_SERIAL_NO) AS TOTAL_CUSTOMERS,
    SUM(QUANTITY) AS TOTAL_QUANTITY
FROM SALES
WHERE ORDER_DATE IS NOT NULL
GROUP BY FORMAT(ORDER_DATE, 'yyyy-MMM')
ORDER BY FORMAT(ORDER_DATE, 'yyyy-MMM');
