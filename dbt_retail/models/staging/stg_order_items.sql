-- Staging model for order items
-- Cleans line item data and validates prices

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_order_items') }}
),

cleaned AS (
    SELECT
        order_item_id,
        order_id,
        product_id,
        quantity,
        ROUND(unit_price, 2) AS unit_price,
        ROUND(quantity * unit_price, 2) AS line_total,
        created_at
        
    FROM source
    WHERE order_item_id IS NOT NULL
      AND order_id IS NOT NULL
      AND product_id IS NOT NULL
      AND quantity > 0
      AND unit_price > 0
)

SELECT * FROM cleaned