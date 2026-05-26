-- Staging model for products
-- Cleans product data and handles discontinued products

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_products') }}
),

cleaned AS (
    SELECT
        product_id,
        TRIM(name) AS product_name,
        TRIM(category) AS category,
        ROUND(price, 2) AS price,
        supplier_id,
        created_at,
        discontinued_at,
        
        -- flag if product is currently active
        CASE 
            WHEN discontinued_at IS NULL THEN TRUE
            WHEN discontinued_at > CURRENT_TIMESTAMP() THEN TRUE
            ELSE FALSE
        END AS is_active
        
    FROM source
    WHERE product_id IS NOT NULL
      AND price > 0
)

SELECT * FROM cleaned