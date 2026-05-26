-- Business rule: order total must match sum of its line items (within 1 cent tolerance)

-- NOTE: In synthetic data this test intentionally fails because total_amount
--          was generated independently from order items. In production, this would
--          flag real data pipeline issues affecting revenue reporting.

WITH order_totals AS (
    SELECT
        order_id,
        total_amount
    FROM {{ ref('fact_orders') }}
    WHERE order_status != 'cancelled'
),
item_totals AS (
    SELECT
        order_id,
        SUM(line_total) AS calculated_total
    FROM {{ ref('fact_order_items') }}
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.total_amount,
    i.calculated_total,
    ABS(o.total_amount - i.calculated_total) AS discrepancy
FROM order_totals o
JOIN item_totals i ON o.order_id = i.order_id
WHERE ABS(o.total_amount - i.calculated_total) > 0.01
