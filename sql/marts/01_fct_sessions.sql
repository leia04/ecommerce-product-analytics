-- Session-level analytical fact table
-- Grain: one row per observed session

CREATE OR REPLACE TABLE
    `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`

CLUSTER BY device_category, acquisition_source

AS

SELECT
    session_key,
    user_pseudo_id,
    ga_session_id,

    MIN(event_date) AS session_date,

    MIN(event_timestamp) AS session_first_event,
    MAX(event_timestamp) AS session_last_event,

    TIMESTAMP_DIFF(
        MAX(event_timestamp),
        MIN(event_timestamp),
        SECOND
    ) AS session_duration_seconds,

    ARRAY_AGG(
        device_category IGNORE NULLS
        ORDER BY event_timestamp, event_name
        LIMIT 1
    )[SAFE_OFFSET(0)] AS device_category,

    ARRAY_AGG(
        country IGNORE NULLS
        ORDER BY event_timestamp, event_name
        LIMIT 1
    )[SAFE_OFFSET(0)] AS country,

    ARRAY_AGG(
        acquisition_source IGNORE NULLS
        ORDER BY event_timestamp, event_name
        LIMIT 1
    )[SAFE_OFFSET(0)] AS acquisition_source,

    ARRAY_AGG(
        acquisition_medium IGNORE NULLS
        ORDER BY event_timestamp, event_name
        LIMIT 1
    )[SAFE_OFFSET(0)] AS acquisition_medium,

    COUNT(*) AS event_count,

    COUNTIF(event_name = 'session_start')
        AS session_start_count,

    COUNTIF(event_name = 'page_view')
        AS page_views,

    COUNTIF(event_name = 'view_item')
        AS product_views,

    COUNTIF(event_name = 'add_to_cart')
        AS cart_events,

    COUNTIF(event_name = 'begin_checkout')
        AS checkout_events,

    COUNTIF(event_name = 'purchase')
        AS purchase_events,

    COUNTIF(event_name = 'view_item') > 0
        AS viewed_product,

    COUNTIF(event_name = 'add_to_cart') > 0
        AS added_to_cart,

    COUNTIF(event_name = 'begin_checkout') > 0
        AS started_checkout,

    COUNTIF(event_name = 'add_shipping_info') > 0
        AS added_shipping_info,

    COUNTIF(event_name = 'add_payment_info') > 0
        AS added_payment_info,

    COUNTIF(event_name = 'purchase') > 0
        AS purchased,

    COALESCE(SUM(engagement_time_msec), 0)
        / 1000.0 AS engagement_seconds,

    SUM(
        CASE
            WHEN is_purchase
            THEN COALESCE(purchase_revenue_usd, 0)
            ELSE 0
        END
    ) AS raw_purchase_revenue_usd

FROM
    `river-lantern-518421-d8.ecommerce_analytics.stg_events`

WHERE
    session_key IS NOT NULL

GROUP BY
    session_key,
    user_pseudo_id,
    ga_session_id;