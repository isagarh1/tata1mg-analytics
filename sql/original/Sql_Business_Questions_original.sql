

-- Find total orders,deliverd orders, revenue and average order value For october 2026:

SELECT 
	COUNT(*) AS total_orders,
	SUM(CASE WHEN order_status = 'Delivered' 
		THEN 1 ELSE 0 END) AS delivered_orders,
	ROUND(SUM(CASE WHEN order_status = 'Delivered' 
		THEN order_value END),2) AS total_revenue,
	ROUND(AVG(CASE WHEN order_status = 'Delivered' 
		THEN order_value END),2) AS avg_order_value
FROM orders
WHERE order_datetime >= '2026-10-01' AND order_datetime < '2026-11-01';


-- List Top 10 Cities by number of orders with each cities % share of all orders:

WITH CTE AS(
SELECT 
	ct.city_name,
	COUNT(*) AS no_of_orders
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN cities ct
ON c.city_id = ct.city_id
GROUP BY ct.city_name
)
SELECT 
	TOP 10
	city_name,
	no_of_orders,
	CAST(no_of_orders * 100.0 / SUM(no_of_orders) OVER() AS DECIMAL(6,2)) AS pct_share 
FROM CTE
ORDER BY no_of_orders DESC;


-- For each express city, find the % of express orders delivered after 60 minutes:
WITH CTE AS(
SELECT 
	ct.city_name,
	COUNT(*) AS express_orders,
	SUM(CASE WHEN DATEDIFF(MINUTE,o.order_datetime,o.delivered_datetime)>60  THEN 1 ELSE 0 END) AS late_delivery_minutes
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN cities ct
ON c.city_id = ct.city_id
WHERE o.delivery_type = 'Express' AND o.delivered_datetime IS NOT NULL
GROUP BY ct.city_name
)
SELECT 
	city_name,
	express_orders,
	late_delivery_minutes,
	CAST(late_delivery_minutes * 100.0 / express_orders AS DECIMAL(6,2)) AS pct_express
FROM CTE
ORDER BY pct_express DESC;


-- Compare fever and cold sales in sept 2025 with sept 2026 by region with YoY growth %:
WITH CTE1 AS (
SELECT 
	p.category,
	oi.unit_price * oi.quantity AS total_sales,
	ct.region,
	o.order_datetime  AS order_date
FROM orders o 
INNER JOIN order_items oi
ON o.order_id = oi.order_id
INNER JOIN products p
ON OI.product_id = P.product_id
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN cities ct
ON c.city_id = ct.city_id
WHERE p.category = 'Fever & Cold ' AND oi.item_status = 'Fulfilled' AND o.order_status = 'Delivered'
)
,SALES_2026 AS(
SELECT 
	region,
	SUM(total_sales) AS sales_2026
FROM CTE1
WHERE order_date >= '2026-09-01' AND order_date < '2026-11-01'
GROUP BY region
)
,SALES_2025 AS(
SELECT 
	region,
	SUM(total_sales) AS sales_2025
FROM CTE1
WHERE order_date >= '2025-09-01' AND order_date < '2025-11-01'
GROUP BY region
),
YOY AS(
SELECT
	sales_2026.region,
	CAST(sales_2026.sales_2026 AS DECIMAL(10,2)) AS TOTAL_REVENUE_2026,
	CAST(SALES_2025.sales_2025 AS DECIMAL(10,2)) AS TOTAL_REVENUE_2025
FROM SALES_2026 
INNER JOIN SALES_2025
ON sales_2026.region = SALES_2025.region
)
SELECT 
	region,
	TOTAL_REVENUE_2025,
	TOTAL_REVENUE_2026,
	CAST((TOTAL_REVENUE_2026 - TOTAL_REVENUE_2025) * 100.0 / NULLIF (TOTAL_REVENUE_2025,0) AS DECIMAL(10,2)) AS yoy_growth
FROM YOY
ORDER BY yoy_growth DESC;


-- Count fever-panel test bookings per city per week since Aug 2026. Flag weeks that jumped more than 50% over the previous week.

WITH CTE1 AS (
    SELECT 
        ct.city_name,
        COUNT(*) AS total_count,
        DATEPART(ISO_WEEK, b.booking_datetime) AS weeks
    FROM lab_bookings b
    INNER JOIN phlebotomists ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    INNER JOIN cities ct
        ON ph.city_id = ct.city_id
    INNER JOIN lab_tests lt
        ON b.test_id = lt.test_id
    WHERE lt.test_category = 'Fever Panel'
      AND b.booking_datetime >= '2026-08-01'
    GROUP BY
        ct.city_name,
        DATEPART(ISO_WEEK, b.booking_datetime)
),
weekly AS (
    SELECT
        *,
        LAG(total_count) OVER(PARTITION BY city_name ORDER BY weeks) AS prev_week
    FROM CTE1
),
NEW AS (
    SELECT
        city_name,
        weeks,
        prev_week,
        total_count,
        (total_count - prev_week) * 100 / NULLIF(prev_week,0) AS WoW_growth
    FROM weekly
    WHERE total_count >= 15
      AND (total_count - prev_week) * 1.0 / NULLIF(prev_week, 0) > 0.5
)
SELECT
    city_name,
	prev_week,
    weeks,
    total_count,
    WoW_growth
FROM NEW
ORDER BY weeks;


-- For Sep–Oct 2026, list Fever & Cold products marked Out of Stock, with orders affected and units lost, by city.

SELECT 
	p.product_name,
	ct.city_name,
	COUNT(DISTINCT o.order_id) AS order_affected
	--SUM(oi.quantity) AS lost_units
FROM order_items oi 
INNER JOIN orders o
ON oi.order_id = o.order_id
INNER JOIN products p
ON p.product_id = oi.product_id
INNER JOIN customers c
ON c.customer_id = o.customer_id
INNER JOIN cities ct
ON ct.city_id = c.city_id
WHERE p.category = 'Fever & Cold' AND oi.item_status = 'Out of Stock' 
	AND o.order_datetime >= '2026-09-01'
  	AND o.order_datetime <  '2026-11-01'
GROUP BY p.product_name,ct.city_name
HAVING COUNT(DISTINCT o.order_id) >=5
ORDER BY order_affected DESC;


-- Rank phlebotomists within each city by completed collections. Return ranks 1 to 3, including ties.

WITH CTE AS(
SELECT 
	ct.city_name,
	p.phlebotomist_name,
	SUM(
		CASE WHEN lb.collection_status = 'Collected' THEN 1 ELSE 0 END) AS collections,
	SUM(
		CASE WHEN lb.collection_status = 'Missed' THEN 1 ELSE 0 END) AS missed
FROM lab_bookings lb
INNER JOIN phlebotomists p
ON lb.phlebotomist_id = p.phlebotomist_id
INNER JOIN cities ct
ON ct.city_id = p.city_id
GROUP BY ct.city_name,
	p.phlebotomist_name
)
,ranked AS(
SELECT *,
	DENSE_RANK() OVER(PARTITION BY city_name ORDER BY collections DESC)  AS rankings
FROM CTE
)
SELECT 
	rankings,
	city_name,
	phlebotomist_name,
	collections
FROM ranked
WHERE rankings < =3
ORDER BY city_name ,rankings;


-- By category, find items switched to a cheaper generic, the % switched, and total customer savings.
WITH CTE AS(
SELECT 
	p.category,
	COUNT(*) AS total_items,

	SUM(
		CASE WHEN oi.substituted_from_product_id IS NOT NULL THEN 1 ELSE 0 END) AS switched_items,

	CAST(SUM(original_op.selling_price - oi.unit_price * oi.quantity) AS DECIMAL(10,2)) AS customer_savings

FROM order_items oi
INNER JOIN products p
ON oi.product_id = p.product_id

LEFT JOIN products original_op
ON original_op.product_id = oi.substituted_from_product_id -- SELF REFERENCE JOIN

WHERE oi.item_status = 'Fulfilled'
GROUP BY p.category
)
SELECT 
	category,
	total_items,
	switched_items,
	customer_savings,
	CAST((switched_items * 100.0) / total_items AS DECIMAL(10,2)) AS pct
FROM CTE
WHERE customer_savings IS NOT NULL
GROUP BY category,
	total_items,
	switched_items,
	customer_savings
ORDER BY customer_savings DESC


-- Pune’s express problem : Which hour of the day has the highest average delivery time?

SELECT 
	TOP 1 WITH TIES
	DATEPART(HOUR,order_datetime) AS order_hour, --  returns 0 to 23 hr
	COUNT(*) AS express_orders,
	AVG(DATEDIFF(SECOND,order_datetime,delivered_datetime)) / 60.0 AS delivery_minutes
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN cities ct
ON c.city_id = ct.city_id
WHERE ct.city_name = 'Pune' AND o.delivered_datetime IS NOT NULL
GROUP BY DATEPART(HOUR,order_datetime)
ORDER BY delivery_minutes DESC;


-- Which acquisition channel brings customers with the highest average order value?
SELECT 
	c.acquisition_channel,
	--COUNT(*) AS total_orders,
	CAST(AVG(o.order_value) AS DECIMAL(6,2)) AS avg_order_value
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
GROUP BY c.acquisition_channel
ORDER BY avg_order_value DESC
