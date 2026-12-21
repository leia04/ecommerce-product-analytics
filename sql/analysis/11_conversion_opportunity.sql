-- Revenue opportunity under conversion uplift scenarios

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

baseline AS (
    SELECT
        COUNT(*) AS total_sessions,
        COUNTIF(p.orders > 0) AS converted_sessions,
        SUM(COALESCE(p.orders, 0)) AS total_orders,
        SUM(COALESCE(p.revenue, 0)) AS total_revenue
    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions` s
    LEFT JOIN valid_orders p
        USING (session_key)
),

metrics AS (
    SELECT
        *,
        SAFE_DIVIDE(
            converted_sessions, total_sessions
        ) AS conversion_rate,

        SAFE_DIVIDE(
            total_revenue, total_orders
        ) AS average_order_value,

        SAFE_DIVIDE(
            total_orders, converted_sessions
        ) AS orders_per_converted_session,

        SAFE_DIVIDE(
            total_revenue, converted_sessions
        ) AS revenue_per_converted_session
    FROM baseline
),

scenarios AS (
    SELECT 0.001 AS uplift, 'Conservative' AS scenario
    UNION ALL
    SELECT 0.0025, 'Moderate'
    UNION ALL
    SELECT 0.005, 'Aggressive'
)

SELECT
    scenario,
    total_sessions,
    converted_sessions,
    total_orders,

    ROUND(total_revenue, 2)
        AS baseline_revenue_usd,

    ROUND(conversion_rate * 100, 3)
        AS baseline_conversion_pct,

    ROUND(uplift * 100, 2)
        AS conversion_uplift_pp,

    ROUND((conversion_rate + uplift) * 100, 3)
        AS target_conversion_pct,

    ROUND(average_order_value, 2)
        AS average_order_value,

    ROUND(total_sessions * uplift)
        AS additional_converted_sessions,

    ROUND(
        total_sessions * uplift
        * orders_per_converted_session
    ) AS estimated_additional_orders,

    ROUND(
        total_sessions * uplift
        * revenue_per_converted_session, 2
    ) AS estimated_additional_revenue_usd,

    ROUND(
        total_revenue
        + total_sessions * uplift
        * revenue_per_converted_session, 2
    ) AS projected_total_revenue_usd,

    ROUND(
        SAFE_DIVIDE(
            total_sessions * uplift
            * revenue_per_converted_session,
            total_revenue
        ) * 100, 2
    ) AS estimated_revenue_growth_pct

FROM metrics
CROSS JOIN scenarios

ORDER BY uplift;