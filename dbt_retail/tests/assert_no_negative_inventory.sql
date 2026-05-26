-- Business rule: inventory quantity can never be negative after cleaning
-- Negative inventory indicates a data pipeline issue upstream
SELECT
    inventory_id,
    product_id,
    warehouse_id,
    quantity
FROM {{ ref('stg_inventory') }}
WHERE quantity < 0
