-- Fact table at order item level (most granular)
-- One row per product per order

WITH order_items AS (
    SELECT *
    FROM {{ ref('stg_order_items') }}
),

orders AS (
    SELECT *
    FROM {{ ref('stg_orders') }}
),

products AS (
    SELECT *
    FROM {{ ref('stg_products') }}
),

final AS (
    SELECT
        oi.order_item_id,
        oi.order_id,
        oi.product_id,
        
        -- order
        o.customer_id,
        o.order_date,
        o.order_status,
        
        -- product
        p.product_name,
        p.category,
        p.price AS product_base_price,
        
        -- item
        oi.quantity,
        oi.unit_price,
        oi.line_total,
        
        -- price variance (did they pay more/less than base price?)
        ROUND(oi.unit_price - p.price, 2) AS price_variance,
        
        oi.created_at
        
    FROM order_items oi
    INNER JOIN orders o
        ON oi.order_id = o.order_id
    LEFT JOIN products p
        ON oi.product_id = p.product_id
)

SELECT * FROM final