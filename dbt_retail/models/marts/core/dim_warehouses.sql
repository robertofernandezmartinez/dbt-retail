-- Dimension table for warehouses
-- Simple master data table

WITH warehouses AS (
    SELECT *
    FROM {{ ref('stg_warehouses') }}
),

final AS (
    SELECT
        warehouse_id,
        warehouse_name,
        location,
        capacity
    FROM warehouses
)

SELECT * FROM final