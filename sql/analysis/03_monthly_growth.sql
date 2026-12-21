-- Monthly business performance and MoM growth

WITH monthly_sessions AS (

    SELECT
        DATE_TRUNC(session_date, MONTH) AS month,

        COUNT(*) AS sessions,

        COUNT(DISTINCT user_pseudo_id)
            AS users,

        COUNTIF(purchased)
            AS purchasing_sessions

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`

    GROUP BY month
),

monthly_purchases AS (

    SELECT
        DATE_TRUNC(purchase_date, MONTH) AS month,

        COUNT(*) AS orders,

        SUM(validated_revenue_usd)
            AS revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

    WHERE is_valid_purchase

    GROUP BY month
),

monthly_metrics AS (

    SELECT
        s.month,
        s.users,
        s.sessions,
        s.purchasing_sessions,

        COALESCE(p.orders, 0) AS orders,

        COALESCE(p.revenue, 0) AS revenue,

        SAFE_DIVIDE(
            s.purchasing_sessions, s.sessions
        ) * 100 AS conversion_rate_pct,

        SAFE_DIVIDE(
            p.revenue, p.orders
        ) AS average_order_value

    FROM monthly_sessions s

    LEFT JOIN monthly_purchases p
        ON s.month = p.month
),

previous_month AS (

    SELECT
        *,

        LAG(revenue) OVER (
            ORDER BY month
        ) AS previous_revenue,

        LAG(sessions) OVER (
            ORDER BY month
        ) AS previous_sessions,

        LAG(orders) OVER (
            ORDER BY month
        ) AS previous_orders,

        LAG(conversion_rate_pct) OVER (
            ORDER BY month
        ) AS previous_conversion_rate,

        LAG(average_order_value) OVER (
            ORDER BY month
        ) AS previous_aov

    FROM monthly_metrics
)

SELECT
    month,
    users,
    sessions,
    purchasing_sessions,
    orders,

    ROUND(revenue, 2) AS revenue_usd,

    ROUND(average_order_value, 2)
        AS average_order_value,

    ROUND(conversion_rate_pct, 2)
        AS conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            revenue - previous_revenue,
            previous_revenue
        ) * 100, 2
    ) AS revenue_mom_growth_pct,

    ROUND(
        SAFE_DIVIDE(
            sessions - previous_sessions,
            previous_sessions
        ) * 100, 2
    ) AS sessions_mom_growth_pct,

    ROUND(
        SAFE_DIVIDE(
            orders - previous_orders,
            previous_orders
        ) * 100, 2
    ) AS orders_mom_growth_pct,

    ROUND(
        conversion_rate_pct - previous_conversion_rate, 2
    ) AS conversion_rate_change_pp,

    ROUND(
        SAFE_DIVIDE(
            average_order_value - previous_aov,
            previous_aov
        ) * 100, 2
    ) AS aov_mom_growth_pct

FROM previous_month

ORDER BY month;