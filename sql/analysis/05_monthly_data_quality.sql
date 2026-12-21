-- Monthly revenue reconciliation and data completeness

WITH monthly_raw AS (

    SELECT
        DATE_TRUNC(event_date, MONTH) AS month,

        COUNTIF(is_purchase)
            AS purchase_events,

        COUNTIF(
            is_purchase
            AND purchase_key IS NULL
        ) AS missing_id_events,

        SUM(
            IF(is_purchase, purchase_revenue_usd, 0)
        ) AS raw_revenue,

        SUM(
            IF(
                is_purchase
                AND purchase_key IS NULL,
                purchase_revenue_usd,
                0
            )
        ) AS missing_id_revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.stg_events`

    GROUP BY month
),

monthly_validated AS (

    SELECT
        DATE_TRUNC(purchase_date, MONTH) AS month,

        COUNT(*) AS validated_orders,

        SUM(validated_revenue_usd)
            AS validated_revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

    WHERE is_valid_purchase

    GROUP BY month
)

SELECT
    r.month,
    r.purchase_events,
    r.missing_id_events,

    ROUND(
        SAFE_DIVIDE(
            r.missing_id_events,
            r.purchase_events
        ) * 100, 2
    ) AS missing_id_rate_pct,

    ROUND(r.raw_revenue, 2)
        AS raw_revenue_usd,

    ROUND(r.missing_id_revenue, 2)
        AS missing_id_revenue_usd,

    COALESCE(v.validated_orders, 0)
        AS validated_orders,

    ROUND(COALESCE(v.validated_revenue, 0), 2)
        AS validated_revenue_usd,

    ROUND(
        SAFE_DIVIDE(
            r.raw_revenue - COALESCE(v.validated_revenue, 0),
            r.raw_revenue
        ) * 100, 2
    ) AS revenue_exclusion_rate_pct

FROM monthly_raw r

LEFT JOIN monthly_validated v
    ON r.month = v.month

ORDER BY r.month;