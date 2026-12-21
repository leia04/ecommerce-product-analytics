-- Product category performance

WITH category_metrics AS (

    SELECT
        COALESCE(
            NULLIF(item_category, ''),
            'Unknown'
        ) AS category,

        COUNT(DISTINCT item_id)
            AS unique_products,

        COUNT(DISTINCT purchase_key)
            AS orders,

        COUNT(DISTINCT user_pseudo_id)
            AS purchasing_users,

        SUM(quantity)
            AS units_sold,

        SUM(item_revenue_usd)
            AS revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchase_items`

    GROUP BY category
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS category_rank,

    category,
    unique_products,
    orders,
    purchasing_users,
    units_sold,

    ROUND(revenue, 2)
        AS revenue_usd,

    ROUND(
        SAFE_DIVIDE(
            revenue,
            SUM(revenue) OVER ()
        ) * 100, 2
    ) AS revenue_share_pct,

    ROUND(
        SAFE_DIVIDE(revenue, units_sold), 2
    ) AS avg_selling_price,

    ROUND(
        SAFE_DIVIDE(revenue, unique_products), 2
    ) AS revenue_per_product,

    ROUND(
        SAFE_DIVIDE(revenue, orders), 2
    ) AS category_revenue_per_order

FROM category_metrics

ORDER BY category_rank, category;