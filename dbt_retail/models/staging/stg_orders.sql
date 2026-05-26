-- Staging model for orders
-- Cleans order data and standardizes status values

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_orders') }}
),

cleaned AS (
    SELECT
        order_id,
        customer_id,
        order_date,
        ROUND(total_amount, 2) AS total_amount,
        
        -- standardize status values
        CASE 
            WHEN status IN ('pending', 'confirmed') THEN 'pending'
            WHEN status = 'shipped' THEN 'shipped'
            WHEN status IN ('delivered', 'completed') THEN 'delivered'
            WHEN status IN ('cancelled', 'refunded') THEN 'cancelled'
            ELSE 'unknown'
        END AS order_status,
        
        created_at,
        updated_at
        
    FROM source
    WHERE order_id IS NOT NULL
      AND customer_id IS NOT NULL  -- orders must have a customer
      AND order_date IS NOT NULL
)

SELECT * FROM cleaned