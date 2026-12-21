-- Device-level business performance

WITH session_metrics AS (

    SELECT
        device_category,

        COUNT(*) AS sessions,

        COUNT(DISTINCT user_pseudo_id)
            AS users,

        COUNTIF(viewed_product)
            AS product_view_sessions,

        COUNTIF(added_to_cart)
            AS cart_sessions,

        COUNTIF(started_checkout)
            AS checkout_sessions,

        COUNTIF(purchased)
            AS purchasing_sessions,

        AVG(session_duration_seconds)
            AS avg_duration,

        AVG(engagement_seconds)
            AS avg_engagement

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`

    GROUP BY device_category
),

purchase_metrics AS (

    SELECT
        device_category,

        COUNT(*) AS orders,

        SUM(validated_revenue_usd)
            AS revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

    WHERE is_valid_purchase

    GROUP BY device_category
),

quality_metrics AS (

    SELECT
        device_category,

        COUNT(*) AS purchase_events,

        COUNTIF(purchase_key IS NULL)
            AS missing_id_events

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.stg_events`

    WHERE is_purchase

    GROUP BY device_category
),

combined AS (

    SELECT
        s.*,

        COALESCE(p.orders, 0) AS orders,

        COALESCE(p.revenue, 0) AS revenue,

        COALESCE(q.purchase_events, 0)
            AS purchase_events,

        COALESCE(q.missing_id_events, 0)
            AS missing_id_events

    FROM session_metrics s

    LEFT JOIN purchase_metrics p
        USING (device_category)

    LEFT JOIN quality_metrics q
        USING (device_category)
)

SELECT
    device_category,
    users,
    sessions,

    ROUND(
        SAFE_DIVIDE(
            sessions,
            SUM(sessions) OVER ()
        ) * 100, 2
    ) AS traffic_share_pct,

    purchasing_sessions,
    orders,

    ROUND(revenue, 2)
        AS revenue_usd,

    ROUND(
        SAFE_DIVIDE(
            revenue,
            SUM(revenue) OVER ()
        ) * 100, 2
    ) AS revenue_share_pct,

    ROUND(
        SAFE_DIVIDE(
            purchasing_sessions, sessions
        ) * 100, 2
    ) AS conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(revenue, orders), 2
    ) AS average_order_value,

    ROUND(
        SAFE_DIVIDE(revenue, sessions), 2
    ) AS revenue_per_session,

    ROUND(
        SAFE_DIVIDE(
            product_view_sessions, sessions
        ) * 100, 2
    ) AS product_view_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            cart_sessions, sessions
        ) * 100, 2
    ) AS cart_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            checkout_sessions, sessions
        ) * 100, 2
    ) AS checkout_rate_pct,

    ROUND(avg_duration, 2)
        AS avg_session_duration,

    ROUND(avg_engagement, 2)
        AS avg_engagement_seconds,

    ROUND(
        SAFE_DIVIDE(
            missing_id_events, purchase_events
        ) * 100, 2
    ) AS missing_transaction_rate_pct

FROM combined

ORDER BY sessions DESC;