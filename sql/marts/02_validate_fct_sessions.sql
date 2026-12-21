-- Validate session-level analytical model

SELECT
    COUNT(*) AS total_sessions,

    COUNT(DISTINCT session_key)
        AS distinct_session_keys,

    COUNT(DISTINCT user_pseudo_id)
        AS total_users,

    SUM(event_count)
        AS total_events,

    SUM(purchase_events)
        AS total_purchase_events,

    COUNTIF(viewed_product)
        AS product_view_sessions,

    COUNTIF(added_to_cart)
        AS cart_sessions,

    COUNTIF(started_checkout)
        AS checkout_sessions,

    COUNTIF(purchased)
        AS purchase_sessions,

    COUNTIF(session_start_count = 0)
        AS sessions_without_start,

    COUNTIF(session_start_count > 1)
        AS sessions_with_multiple_starts,

    COUNTIF(session_duration_seconds < 0)
        AS negative_duration_sessions,

    ROUND(AVG(session_duration_seconds), 2)
        AS avg_session_duration_seconds,

    ROUND(SUM(raw_purchase_revenue_usd), 2)
        AS raw_revenue_usd

FROM
    `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`;