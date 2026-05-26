-- Staging model for warehouses
-- Cleans warehouse master data

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_warehouses') }}
),

cleaned AS (
    SELECT
        warehouse_id,
        TRIM(name) AS warehouse_name,
        TRIM(location) AS location,
        capacity
        
    FROM source
    WHERE warehouse_id IS NOT NULL
)

SELECT * FROM cleaned