/*
Q9 — Pune's Express delivery duration by order placement hour
The uploaded query's description referred to Express delivery but its
WHERE clause did not filter delivery_type. This version includes the
Express-only filter to match the dashboard question and measure.
Returns the hour(s) with the highest average delivery duration.
*/
SELECT TOP (1) WITH TIES
    DATEPART(HOUR, o.order_datetime) AS order_hour,
    COUNT(*) AS completed_express_orders,
    CAST(
        AVG(DATEDIFF(SECOND, o.order_datetime, o.delivered_datetime) * 1.0) / 60.0
        AS DECIMAL(10, 2)
    ) AS average_delivery_minutes
FROM dbo.orders AS o
INNER JOIN dbo.customers AS c
    ON o.customer_id = c.customer_id
INNER JOIN dbo.cities AS ct
    ON c.city_id = ct.city_id
WHERE ct.city_name = 'Pune'
  AND o.delivery_type = 'Express'
  AND o.delivered_datetime IS NOT NULL
GROUP BY DATEPART(HOUR, o.order_datetime)
ORDER BY average_delivery_minutes DESC;
