-- Staging model for shipments
-- Cleans shipment tracking data and calculates delivery delays

WITH source AS (
    SELECT *
    FROM {{ source('retail_raw', 'raw_shipments') }}
),

cleaned AS (
    SELECT
        shipment_id,
        order_id,
        warehouse_id,
        estimated_delivery,
        actual_delivery,
        
        -- standardize shipment status
        CASE 
            WHEN status IN ('processing', 'shipped') THEN 'in_transit'
            WHEN status = 'in_transit' THEN 'in_transit'
            WHEN status = 'delivered' THEN 'delivered'
            WHEN status = 'returned' THEN 'returned'
            ELSE 'unknown'
        END AS shipment_status,
        
        -- calculate delay in days (negative = early / still on-time, positive = late)
        CASE 
            WHEN actual_delivery IS NOT NULL AND estimated_delivery IS NOT NULL
            THEN DATE_DIFF(actual_delivery, estimated_delivery, DAY)
            ELSE NULL
        END AS delivery_delay_days,
        
        created_at
        
    FROM source
    WHERE shipment_id IS NOT NULL
      AND order_id IS NOT NULL
)

SELECT * FROM cleaned