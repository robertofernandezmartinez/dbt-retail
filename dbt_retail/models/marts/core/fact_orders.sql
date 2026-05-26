-- Fact table at order level
-- One row per order with aggregated line item metrics
-- Incremental: only processes new/updated orders on each run
{{
    config(
        materialized='incremental',
        unique_key='order_id',
        on_schema_change='fail'
    )
}}

WITH orders AS (
    SELECT *
    FROM {{ ref('stg_orders') }}
    {% if is_incremental() %}
        -- only process orders updated since last run
        WHERE updated_at > (SELECT MAX(updated_at) FROM {{ this }})
    {% endif %}
),
order_items AS (
    SELECT *
    FROM {{ ref('stg_order_items') }}
),
shipments AS (
    SELECT *
    FROM {{ ref('stg_shipments') }}
),
order_metrics AS (
    SELECT
        order_id,
        COUNT(DISTINCT product_id) AS total_products,
        SUM(quantity) AS total_items,
        SUM(line_total) AS calculated_total
    FROM order_items
    GROUP BY order_id
),
final AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        o.total_amount,
        o.order_status,
        COALESCE(m.total_products, 0) AS total_products,
        COALESCE(m.total_items, 0) AS total_items,
        COALESCE(m.calculated_total, 0.0) AS calculated_total,
        s.warehouse_id,
        s.shipment_status,
        s.estimated_delivery,
        s.actual_delivery,
        s.delivery_delay_days,
        o.created_at,
        o.updated_at
    FROM orders o
    LEFT JOIN order_metrics m
        ON o.order_id = m.order_id
    LEFT JOIN shipments s
        ON o.order_id = s.order_id
    WHERE o.customer_id IN (
        SELECT customer_id FROM {{ ref('dim_customers') }}
    )
)
SELECT * FROM final
