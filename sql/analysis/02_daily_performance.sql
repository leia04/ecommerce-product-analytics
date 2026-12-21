-- Daily business performance and rolling trends

WITH calendar AS (

    SELECT date

    FROM UNNEST(
        GENERATE_DATE_ARRAY(
            DATE '2020-11-01',
            DATE '2021-01-31'
        )
    ) AS date
),

daily_sessions AS (

    SELECT
        session_date AS date,

        COUNT(*) AS sessions,

        COUNT(DISTINCT user_pseudo_id)
            AS users,

        COUNTIF(purchased)
            AS purchasing_sessions,

        COUNTIF(added_to_cart)
            AS cart_sessions,

        COUNTIF(started_checkout)
            AS checkout_sessions

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`

    GROUP BY session_date
),

daily_purchases AS (

    SELECT
        purchase_date AS date,

        COUNT(*) AS orders,

        SUM(validated_revenue_usd)
            AS revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

    WHERE is_valid_purchase

    GROUP BY purchase_date
),

daily_metrics AS (

    SELECT
        c.date,

        FORMAT_DATE('%A', c.date)
            AS day_of_week,

        COALESCE(s.users, 0) AS users,

        COALESCE(s.sessions, 0) AS sessions,

        COALESCE(s.purchasing_sessions, 0)
            AS purchasing_sessions,

        COALESCE(s.cart_sessions, 0)
            AS cart_sessions,

        COALESCE(s.checkout_sessions, 0)
            AS checkout_sessions,

        COALESCE(p.orders, 0) AS orders,

        COALESCE(p.revenue, 0) AS revenue

    FROM calendar c

    LEFT JOIN daily_sessions s
        ON c.date = s.date

    LEFT JOIN daily_purchases p
        ON c.date = p.date
)

SELECT
    date,
    day_of_week,
    users,
    sessions,
    purchasing_sessions,
    cart_sessions,
    checkout_sessions,
    orders,

    ROUND(revenue, 2) AS revenue_usd,

    ROUND(
        SAFE_DIVIDE(revenue, orders), 2
    ) AS average_order_value,

    ROUND(
        SAFE_DIVIDE(purchasing_sessions, sessions) * 100, 2
    ) AS conversion_rate_pct,

    ROUND(
        AVG(revenue) OVER (
            ORDER BY date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS rolling_7d_avg_revenue,

    ROUND(
        AVG(sessions) OVER (
            ORDER BY date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS rolling_7d_avg_sessions,

    ROUND(
        SAFE_DIVIDE(
            SUM(purchasing_sessions) OVER (
                ORDER BY date
                ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
            ),
            SUM(sessions) OVER (
                ORDER BY date
                ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
            )
        ) * 100, 2
    ) AS rolling_7d_conversion_rate_pct

FROM daily_metrics

ORDER BY date;
