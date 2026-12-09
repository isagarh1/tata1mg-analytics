/*
Q4 — Fever & Cold sales: Sep-Oct 2025 vs Sep-Oct 2026, by region
Population: Fulfilled order lines on Delivered orders.
Correction: the supplied script had a trailing space in 'Fever & Cold '.
The source CSV category value is 'Fever & Cold' (no trailing space).
*/
WITH seasonal_sales AS (
    SELECT
        ct.region,
        SUM(
            CASE
                WHEN o.order_datetime >= '2025-09-01'
                 AND o.order_datetime <  '2025-11-01'
                THEN oi.quantity * oi.unit_price
                ELSE 0
            END
        ) AS sales_2025,
        SUM(
            CASE
                WHEN o.order_datetime >= '2026-09-01'
                 AND o.order_datetime <  '2026-11-01'
                THEN oi.quantity * oi.unit_price
                ELSE 0
            END
        ) AS sales_2026
    FROM dbo.orders AS o
    INNER JOIN dbo.order_items AS oi
        ON o.order_id = oi.order_id
    INNER JOIN dbo.products AS p
        ON oi.product_id = p.product_id
    INNER JOIN dbo.customers AS c
        ON o.customer_id = c.customer_id
    INNER JOIN dbo.cities AS ct
        ON c.city_id = ct.city_id
    WHERE p.category = 'Fever & Cold'
      AND oi.item_status = 'Fulfilled'
      AND o.order_status = 'Delivered'
      AND o.order_datetime >= '2025-09-01'
      AND o.order_datetime <  '2026-11-01'
    GROUP BY ct.region
)
SELECT
    region,
    CAST(sales_2025 AS DECIMAL(18, 2)) AS sales_2025,
    CAST(sales_2026 AS DECIMAL(18, 2)) AS sales_2026,
    CAST(
        (sales_2026 - sales_2025) * 100.0 / NULLIF(sales_2025, 0)
        AS DECIMAL(10, 2)
    ) AS yoy_growth_pct
FROM seasonal_sales
ORDER BY yoy_growth_pct DESC;
