-- Daily transaction completeness and event coverage

WITH daily_events AS (

    SELECT
        event_date AS date,

        COUNT(*) AS total_events,

        COUNTIF(event_name = 'view_item')
            AS product_view_events,

        COUNTIF(event_name = 'add_to_cart')
            AS cart_events,

        COUNTIF(event_name = 'begin_checkout')
            AS checkout_events,

        COUNTIF(is_purchase)
            AS purchase_events,

        COUNTIF(
            is_purchase
            AND purchase_key IS NULL
        ) AS missing_transaction_events,

        COUNTIF(
            is_purchase
            AND purchase_key IS NOT NULL
        ) AS identified_purchase_events,

        SUM(
            IF(is_purchase, purchase_revenue_usd, 0)
        ) AS raw_revenue_usd,

        SUM(
            IF(
                is_purchase
                AND purchase_key IS NULL,
                purchase_revenue_usd,
                0
            )
        ) AS missing_id_revenue_usd

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.stg_events`

    GROUP BY event_date
)

SELECT
    *,

    ROUND(
        SAFE_DIVIDE(
            missing_transaction_events,
            purchase_events
        ) * 100, 2
    ) AS missing_transaction_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            missing_id_revenue_usd,
            raw_revenue_usd
        ) * 100, 2
    ) AS missing_revenue_share_pct

FROM daily_events

ORDER BY date;