-- Product-level sales performance and ranking

WITH product_metrics AS (

    SELECT
        item_id,

        ARRAY_AGG(
            item_name IGNORE NULLS
            ORDER BY purchase_date DESC, item_name
            LIMIT 1
        )[SAFE_OFFSET(0)] AS item_name,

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

    GROUP BY item_id
)

SELECT
    DENSE_RANK() OVER (
        ORDER BY revenue DESC
    ) AS revenue_rank,

    item_id,
    item_name,
    orders,
    purchasing_users,
    units_sold,

    ROUND(revenue, 2)
        AS revenue_usd,

    ROUND(
        SAFE_DIVIDE(revenue, SUM(revenue) OVER ()) * 100,
        2
    ) AS revenue_share_pct,

    ROUND(
        SAFE_DIVIDE(revenue, units_sold), 2
    ) AS avg_selling_price,

    ROUND(
        SAFE_DIVIDE(units_sold, orders), 2
    ) AS avg_units_per_order

FROM product_metrics

ORDER BY revenue_rank, item_id;