-- Revenue concentration and Pareto analysis

WITH product_revenue AS (

    SELECT
        item_id,
        SUM(item_revenue_usd) AS revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchase_items`

    GROUP BY item_id
),

ranked_products AS (

    SELECT
        item_id,
        revenue,

        ROW_NUMBER() OVER (
            ORDER BY revenue DESC, item_id
        ) AS product_rank,

        COUNT(*) OVER ()
            AS total_products,

        SUM(revenue) OVER ()
            AS total_revenue,

        SUM(revenue) OVER (
            ORDER BY revenue DESC, item_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue

    FROM product_revenue
)

SELECT
    MAX(total_products)
        AS total_products,

    ROUND(MAX(total_revenue), 2)
        AS total_product_revenue,

    ROUND(
        SAFE_DIVIDE(
            SUM(IF(product_rank <= 10, revenue, 0)),
            MAX(total_revenue)
        ) * 100, 2
    ) AS top_10_revenue_share_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(IF(
                product_rank <= CEIL(total_products * 0.1),
                revenue, 0
            )),
            MAX(total_revenue)
        ) * 100, 2
    ) AS top_10_pct_products_revenue_share,

    ROUND(
        SAFE_DIVIDE(
            SUM(IF(
                product_rank <= CEIL(total_products * 0.2),
                revenue, 0
            )),
            MAX(total_revenue)
        ) * 100, 2
    ) AS top_20_pct_products_revenue_share,

    MIN(
        IF(
            SAFE_DIVIDE(
                cumulative_revenue, total_revenue
            ) >= 0.8,
            product_rank,
            NULL
        )
    ) AS products_generating_80_pct_revenue,

    ROUND(
        SAFE_DIVIDE(
            MIN(IF(
                SAFE_DIVIDE(
                    cumulative_revenue, total_revenue
                ) >= 0.8,
                product_rank,
                NULL
            )),
            MAX(total_products)
        ) * 100, 2
    ) AS product_share_for_80_pct_revenue

FROM ranked_products;