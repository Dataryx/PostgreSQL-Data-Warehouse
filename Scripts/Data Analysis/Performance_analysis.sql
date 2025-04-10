/*
===============================================================================
Performance Analysis (Year-over-Year, Month-over-Month)
===============================================================================
Purpose:
    - To measure the performance of products, customers, or regions over time.
    - For benchmarking and identifying high-performing entities.
    - To track yearly trends and growth.

SQL Functions Used:
    - LAG(): Accesses data from previous rows.
    - AVG() OVER(): Computes average values within partitions.
    - CASE: Defines conditional logic for trend analysis.
===============================================================================
*/

/* Analyze the yearly performance of products by comparing their sales 
to both the average sales performance of the product and the previous year's sales */
WITH CTE AS (
    SELECT
        YEAR(f.ORDER_DATE) AS ORDER_YEAR,
        p.PRODUCT_NAME,
        SUM(f.SALES_AMOUNT) AS CURRENT_SALES
    FROM SALES f
    LEFT JOIN PRODUCTS p
        ON f.PRODUCT_SERIAL_NO = p.PRODUCT_SERIAL_NO
    WHERE f.ORDER_DATE IS NOT NULL
    GROUP BY 
        YEAR(f.ORDER_DATE),
        p.PRODUCT_NAME
)
SELECT
    ORDER_YEAR,
    PRODUCT_NAME,
    CURRENT_SALES,
    AVG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME) AS AVG_SALES,
    CURRENT_SALES - AVG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME) AS DIFF_AVG,
    CASE 
        WHEN CURRENT_SALES - AVG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME) > 0 THEN 'Above Average'
        WHEN CURRENT_SALES - AVG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME) < 0 THEN 'Below Average'
        ELSE 'Average'
    END AS AVG_CHANGE,
    -- Year-over-Year Analysis
    LAG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME ORDER BY ORDER_YEAR) AS PY_SALES,
    CURRENT_SALES - LAG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME ORDER BY ORDER_YEAR) AS DIFF_PY,
    CASE 
        WHEN CURRENT_SALES - LAG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME ORDER BY ORDER_YEAR) > 0 THEN 'Increase'
        WHEN CURRENT_SALES - LAG(CURRENT_SALES) OVER (PARTITION BY PRODUCT_NAME ORDER BY ORDER_YEAR) < 0 THEN 'Decrease'
        ELSE 'No Change'
    END AS PY_CHANGE
FROM CTE
ORDER BY PRODUCT_NAME, ORDER_YEAR;
