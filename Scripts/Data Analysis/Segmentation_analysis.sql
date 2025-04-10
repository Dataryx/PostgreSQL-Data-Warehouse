/*
===============================================================================
Data Segmentation Analysis
===============================================================================
Purpose:
    - To group data into meaningful categories for targeted insights.
    - For customer segmentation, product categorization, or regional analysis.

SQL Functions Used:
    - CASE: Defines custom segmentation logic.
    - GROUP BY: Groups data into segments.
===============================================================================
*/

/*Segment products into cost ranges and 
count how many products fall into each segment*/
WITH CTE AS (
    SELECT
        PRODUCT_SERIAL_NO,
        PRODUCT_NAME,
        PRICE,
        CASE 
            WHEN PRICE < 100 THEN 'Below 100'
            WHEN PRICE BETWEEN 100 AND 500 THEN '100-500'
            WHEN PRICE BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS PRICE_RANGE
    FROM PRODUCTS
)
SELECT 
    PRICE_RANGE,
    COUNT(PRODUCT_SERIAL_NO) AS TOTAL_PRODUCTS
FROM CTE
GROUP BY PRICE_RANGE
ORDER BY TOTAL_PRODUCTS DESC;

/*Group customers into three segments based on their spending behavior:
	- VIP: Customers with at least 12 months of history and spending more than €5,000.
	- Regular: Customers with at least 12 months of history but spending €5,000 or less.
	- New: Customers with a lifespan less than 12 months.
And find the total number of customers by each group
*/
WITH CTE AS (
    SELECT
        c.CUSTOMER_SERIAL_NO,
        SUM(f.SALES_AMOUNT) AS TOTAL_SPENDING,
        MIN(ORDER_DATE) AS FIRST_ORDER,
        MAX(ORDER_DATE) AS LAST_ORDER,
        DATEDIFF(month, MIN(ORDER_DATE), MAX(ORDER_DATE)) AS LIFE_SPAN
    FROM SALES f
    LEFT JOIN CUSTOMERS c
        ON f.CUSTOMER_SERIAL_NO = c.CUSTOMER_SERIAL_NO
    GROUP BY c.CUSTOMER_SERIAL_NO
)
SELECT 
    CUSTOMER_SEGMENT,
    COUNT(CUSTOMER_SERIAL_NO) AS TOTAL_CUSTOMERS
FROM (
    SELECT 
        CUSTOMER_SERIAL_NO,
        CASE 
            WHEN LIFE_SPAN >= 12 AND TOTAL_SPENDING > 5000 THEN 'VIP'
            WHEN LIFE_SPAN >= 12 AND TOTAL_SPENDING <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS CUSTOMER_SEGMENT
    FROM CTE
) AS SEGMENTED_CUSTOMERS
GROUP BY CUSTOMER_SEGMENT
ORDER BY TOTAL_CUSTOMERS DESC;