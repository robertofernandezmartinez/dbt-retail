-- Business rule: every active product must have a valid price
-- An active product without price breaks order processing
SELECT
    product_id,
    product_name,
    price,
    is_active
FROM {{ ref('dim_products') }}
WHERE is_active = true
AND (price IS NULL OR price <= 0)
