-- Executive KPI Summary
-- Analysis period: November 2020 - January 2021

WITH session_metrics AS (

    SELECT
        COUNT(*) AS total_sessions,

        COUNT(DISTINCT user_pseudo_id)
            AS total_users,

        COUNTIF(purchased)
            AS purchasing_sessions,

        COUNT(DISTINCT IF(
            purchased, user_pseudo_id, NULL
        )) AS purchasing_users,

        COUNTIF(viewed_product)
            AS product_view_sessions,

        COUNTIF(added_to_cart)
            AS cart_sessions,

        COUNTIF(started_checkout)
            AS checkout_sessions,

        AVG(session_duration_seconds)
            AS avg_session_duration,

        AVG(engagement_seconds)
            AS avg_engagement_seconds

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`
),

purchase_metrics AS (

    SELECT
        COUNT(*) AS total_orders,

        SUM(validated_revenue_usd)
            AS total_revenue,

        SUM(item_quantity)
            AS total_items_sold

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

    WHERE is_valid_purchase
)

SELECT
    total_users,
    total_sessions,
    purchasing_users,
    purchasing_sessions,
    total_orders,
    total_items_sold,

    ROUND(total_revenue, 2)
        AS total_revenue_usd,

    ROUND(
        SAFE_DIVIDE(total_revenue, total_orders), 2
    ) AS average_order_value,

    ROUND(
        SAFE_DIVIDE(purchasing_sessions, total_sessions) * 100, 2
    ) AS session_conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(purchasing_users, total_users) * 100, 2
    ) AS user_conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(total_revenue, total_sessions), 2
    ) AS revenue_per_session,

    ROUND(
        SAFE_DIVIDE(total_revenue, total_users), 2
    ) AS revenue_per_user,

    ROUND(
        SAFE_DIVIDE(total_sessions, total_users), 2
    ) AS sessions_per_user,

    ROUND(
        SAFE_DIVIDE(product_view_sessions, total_sessions) * 100, 2
    ) AS product_view_rate_pct,

    ROUND(
        SAFE_DIVIDE(cart_sessions, total_sessions) * 100, 2
    ) AS cart_rate_pct,

    ROUND(
        SAFE_DIVIDE(checkout_sessions, total_sessions) * 100, 2
    ) AS checkout_rate_pct,

    ROUND(avg_session_duration, 2)
        AS avg_session_duration_seconds,

    ROUND(avg_engagement_seconds, 2)
        AS avg_engagement_seconds

FROM session_metrics
CROSS JOIN purchase_metrics;
