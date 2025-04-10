/*
===============================================================================
Part-to-Whole Analysis
===============================================================================
Purpose:
    - To compare performance or metrics across dimensions or time periods.
    - To evaluate differences between categories.
    - Useful for A/B testing or regional comparisons.

SQL Functions Used:
    - SUM(), AVG(): Aggregates values for comparison.
    - Window Functions: SUM() OVER() for total calculations.
===============================================================================
*/
-- Which categories contribute the most to overall sales?
WITH CTE AS (
    SELECT
        p.CATEGORY,
        SUM(f.SALES_AMOUNT) AS TOTAL_SALES
    FROM SALES f
    LEFT JOIN PRODUCTS p
        ON p.PRODUCT_SERIAL_NO = f.PRODUCT_SERIAL_NO
    GROUP BY p.CATEGORY
)
SELECT
    CATEGORY,
    TOTAL_SALES,
    SUM(TOTAL_SALES) OVER () AS OVERALL_SALES,
    ROUND((CAST(TOTAL_SALES AS FLOAT) / SUM(TOTAL_SALES) OVER ()) * 100, 2) AS TOTAL_PERCENTAGE
FROM CTE
ORDER BY TOTAL_SALES DESC;