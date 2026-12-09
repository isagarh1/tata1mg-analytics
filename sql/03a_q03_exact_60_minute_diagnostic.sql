/*
Q3 diagnostic — count Express orders delivered in exactly 60 minutes.
The source data has second-level timestamps.
Expected CSV cross-check: 87 rows overall.
*/
SELECT
    ct.city_name,
    COUNT(*) AS exact_60_minute_express_orders
FROM dbo.orders AS o
INNER JOIN dbo.customers AS c
    ON o.customer_id = c.customer_id
INNER JOIN dbo.cities AS ct
    ON c.city_id = ct.city_id
WHERE o.delivery_type = 'Express'
  AND o.delivered_datetime IS NOT NULL
  AND DATEDIFF(SECOND, o.order_datetime, o.delivered_datetime) = 3600
GROUP BY ct.city_name
ORDER BY ct.city_name;

-- Overall exact-60-minute Express order count
SELECT
    COUNT(*) AS exact_60_minute_express_orders
FROM dbo.orders AS o
WHERE o.delivery_type = 'Express'
  AND o.delivered_datetime IS NOT NULL
  AND DATEDIFF(SECOND, o.order_datetime, o.delivered_datetime) = 3600;
