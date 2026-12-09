/*
Q2 — Top 10 cities by order count and share
An order's city is assigned through its customer.
*/
WITH city_orders AS (
    SELECT
        ct.city_name,
        COUNT(*) AS no_of_orders
    FROM dbo.orders AS o
    INNER JOIN dbo.customers AS c
        ON o.customer_id = c.customer_id
    INNER JOIN dbo.cities AS ct
        ON c.city_id = ct.city_id
    GROUP BY ct.city_name
)
SELECT TOP (10)
    city_name,
    no_of_orders,
    CAST(
        no_of_orders * 100.0 / NULLIF(SUM(no_of_orders) OVER (), 0)
        AS DECIMAL(6, 2)
    ) AS pct_share
FROM city_orders
ORDER BY no_of_orders DESC, city_name;
