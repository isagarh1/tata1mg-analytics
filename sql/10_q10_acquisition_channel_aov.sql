/*
Q10 — Average order value by acquisition channel
This preserves the uploaded query's population: all orders, regardless
of order_status. If management intends Delivered-only AOV, add
WHERE o.order_status = 'Delivered' and reconcile the dashboard.
*/
SELECT
    c.acquisition_channel,
    COUNT(*) AS orders_in_aov_population,
    CAST(AVG(o.order_value) AS DECIMAL(10, 2)) AS average_order_value
FROM dbo.orders AS o
INNER JOIN dbo.customers AS c
    ON o.customer_id = c.customer_id
GROUP BY c.acquisition_channel
ORDER BY average_order_value DESC;
