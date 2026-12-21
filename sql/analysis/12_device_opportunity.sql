-- Device-level conversion gap opportunity

WITH valid_orders AS (
    SELECT
        session_key,
        COUNT(DISTINCT purchase_key) AS orders,
        SUM(validated_revenue_usd) AS revenue
    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`
    WHERE is_valid_purchase = TRUE
    GROUP BY session_key
),

device_metrics AS (
    SELECT
        s.device_category,

        COUNT(*) AS sessions,

        COUNTIF(p.orders > 0)
            AS converted_sessions,

        SUM(COALESCE(p.orders, 0))
            AS orders,

        SUM(COALESCE(p.revenue, 0))
            AS revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions` s
    LEFT JOIN valid_orders p
        USING (session_key)

    GROUP BY s.device_category
),

device_rates AS (
    SELECT
        *,
        SAFE_DIVIDE(
            converted_sessions, sessions
        ) AS conversion_rate,

        SAFE_DIVIDE(
            revenue, converted_sessions
        ) AS revenue_per_converted_session

    FROM device_metrics
),

benchmark AS (
    SELECT
        MAX(conversion_rate) AS benchmark_rate
    FROM device_rates
    WHERE sessions >= 1000
),

opportunities AS (
    SELECT
        d.*,
        b.benchmark_rate,

        GREATEST(
            b.benchmark_rate - d.conversion_rate,
            0
        ) AS conversion_gap

    FROM device_rates d
    CROSS JOIN benchmark b
)

SELECT
    device_category,
    sessions,
    converted_sessions,
    orders,

    ROUND(revenue, 2)
        AS revenue_usd,

    ROUND(conversion_rate * 100, 3)
        AS current_conversion_pct,

    ROUND(benchmark_rate * 100, 3)
        AS benchmark_conversion_pct,

    ROUND(conversion_gap * 100, 3)
        AS conversion_gap_pp,

    ROUND(revenue_per_converted_session, 2)
        AS revenue_per_converted_session,

    ROUND(
        sessions * conversion_gap * 0.5
    ) AS additional_sessions_50pct_gap,

    ROUND(
        sessions * conversion_gap * 0.5
        * revenue_per_converted_session, 2
    ) AS additional_revenue_50pct_gap,

    ROUND(
        sessions * conversion_gap
    ) AS additional_sessions_100pct_gap,

    ROUND(
        sessions * conversion_gap
        * revenue_per_converted_session, 2
    ) AS additional_revenue_100pct_gap

FROM opportunities

ORDER BY additional_revenue_50pct_gap DESC;