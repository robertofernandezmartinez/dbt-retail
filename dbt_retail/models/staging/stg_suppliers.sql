-- Staging model for suppliers
-- Cleans supplier master data

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_suppliers') }}
),

cleaned AS (
    SELECT
        supplier_id,
        TRIM(name) AS supplier_name,
        TRIM(country) AS country,
        lead_time_days
        
    FROM source
    WHERE supplier_id IS NOT NULL
      AND lead_time_days > 0
)

SELECT * FROM cleaned