/*
Q1 — October 2026 order performance
Grain: One row for October 2026.
Revenue and AOV are calculated on Delivered orders only.
*/
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    CAST(
        SUM(CASE WHEN order_status = 'Delivered' THEN order_value END)
        AS DECIMAL(18, 2)
    ) AS delivered_revenue,
    CAST(
        AVG(CASE WHEN order_status = 'Delivered' THEN order_value END)
        AS DECIMAL(18, 2)
    ) AS delivered_aov
FROM dbo.orders
WHERE order_datetime >= '2026-10-01'
  AND order_datetime <  '2026-11-01';
