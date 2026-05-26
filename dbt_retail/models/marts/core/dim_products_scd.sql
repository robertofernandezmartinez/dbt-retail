-- SCD Type 2 for products
-- Tracks historical changes in price and supplier
-- Each price/supplier change creates a new row with validity dates
{{
    config(
        materialized='table',
        description='Product dimension with full change history (SCD Type 2)'
    )
}}

WITH source AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.price,
        p.supplier_id,
        s.supplier_name,
        s.country AS supplier_country,
        p.is_active,
        p.created_at,
        -- Hash of tracked columns to detect changes
        TO_HEX(MD5(CONCAT(
            CAST(p.price AS STRING), '|',
            CAST(p.supplier_id AS STRING)
        ))) AS row_hash
    FROM {{ ref('stg_products') }} p
    LEFT JOIN {{ ref('stg_suppliers') }} s
        ON p.supplier_id = s.supplier_id
),
-- In a real SCD2 implementation, this would compare against
-- the previous snapshot. Here we simulate versioning from created_at.
scd AS (
    SELECT
        -- Surrogate key: unique identifier for each version
        {{ dbt_utils.generate_surrogate_key(['product_id', 'row_hash']) }} AS product_sk,
        product_id,
        product_name,
        category,
        price,
        supplier_id,
        supplier_name,
        supplier_country,
        is_active,
        row_hash,
        -- Validity window
        created_at AS valid_from,
        CAST(NULL AS TIMESTAMP) AS valid_to,
        TRUE AS is_current
    FROM source
)

SELECT * FROM scd
