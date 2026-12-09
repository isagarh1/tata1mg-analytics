/*
Q6 — Out-of-stock impact by city and Fever & Cold product
Period: Sep-Oct 2026.
Orders affected is a DISTINCT order count per city-product combination.
Units lost is the sum of the out-of-stock order-line quantities.
Only combinations with at least five affected orders are returned.
*/
SELECT
    ct.city_name,
    p.product_name,
    COUNT(DISTINCT o.order_id) AS orders_affected,
    SUM(oi.quantity) AS units_lost
FROM dbo.order_items AS oi
INNER JOIN dbo.orders AS o
    ON oi.order_id = o.order_id
INNER JOIN dbo.products AS p
    ON p.product_id = oi.product_id
INNER JOIN dbo.customers AS c
    ON c.customer_id = o.customer_id
INNER JOIN dbo.cities AS ct
    ON ct.city_id = c.city_id
WHERE p.category = 'Fever & Cold'
  AND oi.item_status = 'Out of Stock'
  AND o.order_datetime >= '2026-09-01'
  AND o.order_datetime <  '2026-11-01'
GROUP BY
    ct.city_name,
    p.product_name
HAVING COUNT(DISTINCT o.order_id) >= 5
ORDER BY orders_affected DESC, ct.city_name, p.product_name;
