/*
Q3 — Percentage of completed Express orders delivered after 60 minutes
Denominator: Express orders with a recorded delivered_datetime.
Strict breach rule: elapsed seconds > 3,600.
Use DATEDIFF(SECOND) to align with the Power BI DAX measure and avoid
floating-point date-plus-TIME comparison behaviour.
*/
WITH express_orders AS (
    SELECT
        ct.city_name,
        o.order_id,
        CASE
            WHEN DATEDIFF(SECOND, o.order_datetime, o.delivered_datetime) > 3600
            THEN 1 ELSE 0
        END AS breached_60_minutes
    FROM dbo.orders AS o
    INNER JOIN dbo.customers AS c
        ON o.customer_id = c.customer_id
    INNER JOIN dbo.cities AS ct
        ON c.city_id = ct.city_id
    WHERE o.delivery_type = 'Express'
      AND o.delivered_datetime IS NOT NULL
)
SELECT
    city_name,
    COUNT(*) AS completed_express_orders,
    SUM(breached_60_minutes) AS breached_orders,
    CAST(
        SUM(breached_60_minutes) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(6, 2)
    ) AS express_sla_breach_pct
FROM express_orders
GROUP BY city_name
ORDER BY express_sla_breach_pct DESC, city_name;
