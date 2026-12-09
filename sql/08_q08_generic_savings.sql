/*
Q8 — Cheaper generic substitution by category
Denominator: all Fulfilled order lines in each category.
Switched item: fulfilled line where the purchased product is Generic,
an original product is recorded, and original catalogue selling_price
is greater than the fulfilled generic unit_price.
Estimated saving = (original selling_price - generic unit_price) * quantity.
*/
WITH fulfilled_lines AS (
    SELECT
        p.category,
        oi.order_item_id,
        oi.quantity,
        oi.unit_price,
        p.brand_type,
        original_op.product_id AS original_product_id,
        original_op.selling_price AS original_selling_price,
        CASE
            WHEN oi.substituted_from_product_id IS NOT NULL
             AND p.brand_type = 'Generic'
             AND original_op.product_id IS NOT NULL
             AND original_op.selling_price > oi.unit_price
            THEN 1 ELSE 0
        END AS is_cheaper_generic_switch
    FROM dbo.order_items AS oi
    INNER JOIN dbo.products AS p
        ON oi.product_id = p.product_id
    LEFT JOIN dbo.products AS original_op
        ON original_op.product_id = oi.substituted_from_product_id
    WHERE oi.item_status = 'Fulfilled'
),
category_summary AS (
    SELECT
        category,
        COUNT(*) AS total_fulfilled_items,
        SUM(is_cheaper_generic_switch) AS cheaper_generic_items,
        SUM(
            CASE
                WHEN is_cheaper_generic_switch = 1
                THEN (original_selling_price - unit_price) * quantity
                ELSE 0
            END
        ) AS estimated_customer_savings
    FROM fulfilled_lines
    GROUP BY category
)
SELECT
    category,
    total_fulfilled_items,
    cheaper_generic_items,
    CAST(
        cheaper_generic_items * 100.0 / NULLIF(total_fulfilled_items, 0)
        AS DECIMAL(10, 2)
    ) AS cheaper_generic_switch_pct,
    CAST(estimated_customer_savings AS DECIMAL(18, 2)) AS estimated_customer_savings
FROM category_summary
ORDER BY estimated_customer_savings DESC;
