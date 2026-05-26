-- Dimension table for products
-- Enriches product data with supplier information

WITH products AS (
    SELECT *
    FROM {{ ref('stg_products') }}
),

suppliers AS (
    SELECT *
    FROM {{ ref('stg_suppliers') }}
),

final AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.price,
        p.is_active,
        p.discontinued_at,
        
        -- supplier info
        p.supplier_id,
        s.supplier_name,
        s.country AS supplier_country,
        s.lead_time_days,
        
        p.created_at
        
    FROM products p
    LEFT JOIN suppliers s
        ON p.supplier_id = s.supplier_id
)

SELECT * FROM final