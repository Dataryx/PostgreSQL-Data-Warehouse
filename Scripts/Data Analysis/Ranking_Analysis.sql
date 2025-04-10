/*
===============================================================================
Ranking Analysis
===============================================================================
Purpose:
    - To rank items (e.g., products, customers) based on performance or other metrics.
    - To identify top performers or laggards.

SQL Functions Used:
    - Window Ranking Functions: RANK(), DENSE_RANK(), ROW_NUMBER(), TOP
    - Clauses: GROUP BY, ORDER BY
===============================================================================
*/

-- Which 5 products Generating the Highest Revenue?
-- Simple Ranking
SELECT TOP 5
    p.PRODUCT_NAME,
    SUM(f.SALES_AMOUNT) AS TOTAL_REVENUE
FROM SALES f
LEFT JOIN PRODUCTS p
    ON p.PRODUCT_SERIAL_NO = f.PRODUCT_SERIAL_NO
GROUP BY p.PRODUCT_NAME
ORDER BY TOTAL_REVENUE DESC;

-- Complex but Flexibly Ranking Using Window Functions
SELECT *
FROM (
    SELECT
        p.PRODUCT_NAME,
        SUM(f.SALES_AMOUNT) AS TOTAL_REVENUE,
        RANK() OVER (ORDER BY SUM(f.SALES_AMOUNT) DESC) AS RANK_PRODUCTS
    FROM SALES f
    LEFT JOIN PRODUCTS p
        ON p.PRODUCT_SERIAL_NO = f.PRODUCT_SERIAL_NO
    GROUP BY p.PRODUCT_NAME
) AS RANKED_PRODUCTS
WHERE RANK_PRODUCTS <= 5;

-- What are the 5 worst-performing products in terms of sales?
SELECT TOP 5
    p.PRODUCT_NAME,
    SUM(f.SALES_AMOUNT) AS TOTAL_REVENUE
FROM SALES f
LEFT JOIN PRODUCTS p
    ON p.PRODUCT_SERIAL_NO = f.PRODUCT_SERIAL_NO
GROUP BY p.PRODUCT_NAME
ORDER BY TOTAL_REVENUE;

-- Find the top 10 customers who have generated the highest revenue
SELECT TOP 10
    c.CUSTOMER_SERIAL_NO,
    c.FIRST_NAME,
    c.LAST_NAME,
    SUM(f.SALES_AMOUNT) AS TOTAL_REVENUE
FROM SALES f
LEFT JOIN CUSTOMERS c
    ON c.CUSTOMER_SERIAL_NO = f.CUSTOMER_SERIAL_NO
GROUP BY 
    c.CUSTOMER_SERIAL_NO,
    c.FIRST_NAME,
    c.LAST_NAME
ORDER BY TOTAL_REVENUE DESC;

-- The 3 customers with the fewest orders placed
SELECT TOP 3
    c.CUSTOMER_SERIAL_NO,
    c.FIRST_NAME,
    c.LAST_NAME,
    COUNT(DISTINCT ORDER_NUMBER) AS TOTAL_ORDERS
FROM SALES f
LEFT JOIN CUSTOMERS c
    ON c.CUSTOMER_SERIAL_NO = f.CUSTOMER_SERIAL_NO
GROUP BY 
    c.CUSTOMER_SERIAL_NO,
    c.FIRST_NAME,
    c.LAST_NAME
ORDER BY TOTAL_ORDERS;
