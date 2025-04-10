/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
-- =============================================================================
-- Create Report: PRODUCT_REPORT
-- =============================================================================
IF OBJECT_ID('PRODUCT_REPORT', 'V') IS NOT NULL
    DROP VIEW PRODUCT_REPORT;
GO

CREATE VIEW PRODUCT_REPORT AS

WITH CTE AS (
/*---------------------------------------------------------------------------
1) Base Query: Retrieves core columns from fact_sales and dim_products
---------------------------------------------------------------------------*/
    SELECT
	    f.ORDER_NUMBER,
        f.ORDER_DATE,
		f.CUSTOMER_SERIAL_NO,
        f.SALES_AMOUNT,
        f.QUANTITY,
        p.PRODUCT_SERIAL_NO,
        p.PRODUCT_NAME,
        p.CATEGORY,
        p.SUB_CATEGORY,
        p.PRICE
    FROM SALES f
    LEFT JOIN PRODUCTS p
        ON f.PRODUCT_SERIAL_NO = p.PRODUCT_SERIAL_NO
    WHERE ORDER_DATE IS NOT NULL  -- only consider valid sales dates
),

CTE1 AS (
/*---------------------------------------------------------------------------
2) Product Aggregations: Summarizes key metrics at the product level
---------------------------------------------------------------------------*/
SELECT
    PRODUCT_SERIAL_NO,
    PRODUCT_NAME,
    CATEGORY,
    SUB_CATEGORY,
    PRICE,
    DATEDIFF(MONTH, MIN(ORDER_DATE), MAX(ORDER_DATE)) AS LIFE_SPAN,
    MAX(ORDER_DATE) AS LAST_SALE_DATE,
    COUNT(DISTINCT ORDER_NUMBER) AS TOTAL_ORDERS,
	COUNT(DISTINCT CUSTOMER_SERIAL_NO) AS TOTAL_CUSTOMERS,
    SUM(SALES_AMOUNT) AS TOTAL_SALES,
    SUM(QUANTITY) AS TOTAL_QUANTITY,
	ROUND(AVG(CAST(SALES_AMOUNT AS FLOAT) / NULLIF(QUANTITY, 0)),1) AS AVG_SELLING_PRICE
FROM CTE

GROUP BY
    PRODUCT_SERIAL_NO,
    PRODUCT_NAME,
    CATEGORY,
    SUB_CATEGORY,
    PRICE
)

/*---------------------------------------------------------------------------
  3) Final Query: Combines all product results into one output
---------------------------------------------------------------------------*/
SELECT 
	PRODUCT_SERIAL_NO,
	PRODUCT_NAME,
	CATEGORY,
	SUB_CATEGORY,
	PRICE,
	LAST_SALE_DATE,
	DATEDIFF(MONTH, LAST_SALE_DATE, GETDATE()) AS RECENCY_IN_MONTHS,
	CASE
		WHEN TOTAL_SALES > 50000 THEN 'High-Performer'
		WHEN TOTAL_SALES >= 10000 THEN 'Mid-Range'
		ELSE 'Low-Performer'
	END AS PRODUCT_SEGMENT,
	LIFE_SPAN,
	TOTAL_ORDERS,
	TOTAL_SALES,
	TOTAL_QUANTITY,
	TOTAL_CUSTOMERS,
	AVG_SELLING_PRICE,
	-- Average Order Revenue (AOR)
	CASE 
		WHEN TOTAL_ORDERS = 0 THEN 0
		ELSE TOTAL_SALES / TOTAL_ORDERS
	END AS AVG_ORDER_REVENUE,

	-- Average Monthly Revenue
	CASE
		WHEN LIFE_SPAN = 0 THEN TOTAL_SALES
		ELSE TOTAL_SALES / LIFE_SPAN
	END AS AVG_MONTHLY_REVENUE

FROM CTE1 