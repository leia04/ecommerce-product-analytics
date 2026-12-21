-- Session-level funnel baseline
-- Independent stage participation, not sequential conversion

WITH funnel_counts AS (

    SELECT
        COUNT(*) AS total_sessions,

        COUNTIF(viewed_product)
            AS product_view_sessions,

        COUNTIF(added_to_cart)
            AS cart_sessions,

        COUNTIF(started_checkout)
            AS checkout_sessions,

        COUNTIF(added_shipping_info)
            AS shipping_sessions,

        COUNTIF(added_payment_info)
            AS payment_sessions,

        COUNTIF(purchased)
            AS purchase_sessions

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`
),

funnel_stages AS (

    SELECT
        stage.stage_order,
        stage.stage_name,
        stage.sessions,
        total_sessions

    FROM funnel_counts

    CROSS JOIN UNNEST([
        STRUCT(
            1 AS stage_order,
            'Session' AS stage_name,
            total_sessions AS sessions
        ),
        STRUCT(
            2,
            'View Item',
            product_view_sessions
        ),
        STRUCT(
            3,
            'Add to Cart',
            cart_sessions
        ),
        STRUCT(
            4,
            'Begin Checkout',
            checkout_sessions
        ),
        STRUCT(
            5,
            'Add Shipping Info',
            shipping_sessions
        ),
        STRUCT(
            6,
            'Add Payment Info',
            payment_sessions
        ),
        STRUCT(
            7,
            'Purchase',
            purchase_sessions
        )
    ]) AS stage
)

SELECT
    stage_order,
    stage_name,
    sessions,

    ROUND(
        SAFE_DIVIDE(
            sessions,
            total_sessions
        ) * 100,
        2
    ) AS overall_reach_pct,

    LAG(sessions) OVER (
        ORDER BY stage_order
    ) AS previous_stage_sessions,

    ROUND(
        SAFE_DIVIDE(
            sessions,
            LAG(sessions) OVER (
                ORDER BY stage_order
            )
        ) * 100,
        2
    ) AS stage_count_ratio_pct

FROM funnel_stages

ORDER BY stage_order;