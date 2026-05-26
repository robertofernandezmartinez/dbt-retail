-- Dimension table for customers
-- Deduplicates customer records and enriches with lifetime metrics

WITH deduped_customers AS (
    SELECT *
    FROM {{ ref('stg_customers') }}
    WHERE row_num = 1  -- keep only most recent record per email
),

customer_order_metrics AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS lifetime_orders,
        SUM(o.total_amount) AS lifetime_revenue,
        MIN(o.order_date) AS first_order_date,
        MAX(o.order_date) AS last_order_date,
        
        -- days since last order
        DATE_DIFF(CURRENT_DATE(), MAX(o.order_date), DAY) AS days_since_last_order
        
    FROM {{ ref('stg_orders') }} o
    WHERE o.order_status != 'cancelled'  -- exclude cancelled orders from metrics
    GROUP BY o.customer_id
),

final AS (
    SELECT
        c.customer_id,
        c.email,
        c.first_name,
        c.last_name,
        c.city,
        c.country,
        c.customer_since,
        
        -- if null, then 0
        CASE 
            WHEN m.lifetime_orders IS NULL THEN 0
            ELSE m.lifetime_orders
        END AS lifetime_orders,
        CASE 
            WHEN m.lifetime_revenue IS NULL THEN 0.0
            ELSE m.lifetime_revenue
        END AS lifetime_revenue,

        m.first_order_date,
        m.last_order_date,
        m.days_since_last_order,
        
        -- customer segmentation by loyalty (macro)
        {{ customer_segmentation('m.lifetime_orders') }} AS customer_segment,
        
        c.created_at,
        c.updated_at
        
    FROM deduped_customers c
    LEFT JOIN customer_order_metrics m
        ON c.customer_id = m.customer_id
)

SELECT * FROM final