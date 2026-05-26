-- Staging model for customers
-- Cleans raw customer data and prepares for deduplication

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_customers') }}
),

cleaned AS (
    SELECT
        customer_id,
        LOWER(TRIM(email)) AS email,
        TRIM(phone) AS phone,
        TRIM(first_name) AS first_name,
        TRIM(last_name) AS last_name,
        TRIM(address) AS address,
        TRIM(city) AS city,
        country,
        customer_since,
        created_at,
        updated_at,
        
        -- customers with more than one email (1 is the most recent one)
        ROW_NUMBER() OVER (
            PARTITION BY LOWER(TRIM(email))
            ORDER BY created_at DESC
        ) AS row_num
        
    FROM source
    WHERE customer_id IS NOT NULL  -- Filter out invalid records
)

SELECT * FROM cleaned