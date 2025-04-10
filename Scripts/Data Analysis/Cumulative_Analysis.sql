/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
    - To calculate running totals or moving averages for key metrics.
    - To track performance over time cumulatively.
    - Useful for growth analysis or identifying long-term trends.

SQL Functions Used:
    - Window Functions: SUM() OVER(), AVG() OVER()
===============================================================================
*/

-- Calculate the total sales per month 
-- and the running total of sales over time 
SELECT
	ORDER_DATE,
	TOTAL_SALES,
	SUM(TOTAL_SALES) OVER (ORDER BY ORDER_DATE) AS RUNNING_TOTAL_SALES,
	AVG(AVG_PRICE) OVER (ORDER BY ORDER_DATE) AS MOVING_AVERAGE_PRICE
FROM
(
    SELECT 
        DATETRUNC(year, ORDER_DATE) AS ORDER_DATE,
        SUM(SALES_AMOUNT) AS TOTAL_SALES,
        AVG(PRICE) AS AVG_PRICE
    FROM SALES
    WHERE ORDER_DATE IS NOT NULL
    GROUP BY DATETRUNC(year, ORDER_DATE)
) t
