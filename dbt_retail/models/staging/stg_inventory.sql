-- Staging model for inventory
-- Cleans inventory data and handles negative/float quantities

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_inventory') }}
),

cleaned AS (
    SELECT
        inventory_id,
        warehouse_id,
        product_id,
        
        -- Handle negative/float quantities
        CASE 
            WHEN quantity < 0 THEN 0
            WHEN quantity != CAST(quantity AS INT64) THEN CAST(ROUND(quantity, 0) AS INT64)
            ELSE CAST(quantity AS INT64)
        END AS quantity,
        
        last_updated
        
    FROM source
    WHERE inventory_id IS NOT NULL
      AND warehouse_id IS NOT NULL
      AND product_id IS NOT NULL
)

SELECT * FROM cleaned