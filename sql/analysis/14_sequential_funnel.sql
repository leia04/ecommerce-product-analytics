-- Strict sequential session-level conversion funnel

WITH session_events AS (

    SELECT
        session_key,

        ARRAY_AGG(
            STRUCT(event_name, event_timestamp)
            ORDER BY event_timestamp
        ) AS events

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.stg_events`

    GROUP BY session_key
),

product_view AS (

    SELECT
        *,

        (
            SELECT MIN(e.event_timestamp)
            FROM UNNEST(events) AS e
            WHERE e.event_name = 'view_item'
        ) AS view_time

    FROM session_events
),

cart AS (

    SELECT
        *,

        (
            SELECT MIN(e.event_timestamp)
            FROM UNNEST(events) AS e
            WHERE e.event_name = 'add_to_cart'
                AND e.event_timestamp > view_time
        ) AS cart_time

    FROM product_view
),

checkout AS (

    SELECT
        *,

        (
            SELECT MIN(e.event_timestamp)
            FROM UNNEST(events) AS e
            WHERE e.event_name = 'begin_checkout'
                AND e.event_timestamp > cart_time
        ) AS checkout_time

    FROM cart
),

shipping AS (

    SELECT
        *,

        (
            SELECT MIN(e.event_timestamp)
            FROM UNNEST(events) AS e
            WHERE e.event_name = 'add_shipping_info'
                AND e.event_timestamp > checkout_time
        ) AS shipping_time

    FROM checkout
),

payment AS (

    SELECT
        *,

        (
            SELECT MIN(e.event_timestamp)
            FROM UNNEST(events) AS e
            WHERE e.event_name = 'add_payment_info'
                AND e.event_timestamp > shipping_time
        ) AS payment_time

    FROM shipping
),

purchase AS (

    SELECT
        *,

        (
            SELECT MIN(e.event_timestamp)
            FROM UNNEST(events) AS e
            WHERE e.event_name = 'purchase'
                AND e.event_timestamp > payment_time
        ) AS purchase_time

    FROM payment
),

funnel_counts AS (

    SELECT
        COUNT(*) AS total_sessions,
        COUNTIF(view_time IS NOT NULL) AS view_sessions,
        COUNTIF(cart_time IS NOT NULL) AS cart_sessions,
        COUNTIF(checkout_time IS NOT NULL) AS checkout_sessions,
        COUNTIF(shipping_time IS NOT NULL) AS shipping_sessions,
        COUNTIF(payment_time IS NOT NULL) AS payment_sessions,
        COUNTIF(purchase_time IS NOT NULL) AS purchase_sessions

    FROM purchase
),

funnel_stages AS (

    SELECT
        stage.stage_order,
        stage.stage_name,
        stage.sessions,
        total_sessions

    FROM funnel_counts

    CROSS JOIN UNNEST([
        STRUCT(1 AS stage_order,
               'Session' AS stage_name,
               total_sessions AS sessions),
        STRUCT(2, 'View Item', view_sessions),
        STRUCT(3, 'Add to Cart', cart_sessions),
        STRUCT(4, 'Begin Checkout', checkout_sessions),
        STRUCT(5, 'Add Shipping Info', shipping_sessions),
        STRUCT(6, 'Add Payment Info', payment_sessions),
        STRUCT(7, 'Purchase', purchase_sessions)
    ]) AS stage
),

stage_comparison AS (

    SELECT
        *,
        LAG(sessions) OVER (
            ORDER BY stage_order
        ) AS previous_stage_sessions

    FROM funnel_stages
)

SELECT
    stage_order,
    stage_name,
    sessions,

    ROUND(
        SAFE_DIVIDE(sessions, total_sessions) * 100,
        2
    ) AS overall_conversion_pct,

    previous_stage_sessions,

    previous_stage_sessions - sessions
        AS dropoff_sessions,

    ROUND(
        SAFE_DIVIDE(sessions, previous_stage_sessions) * 100,
        2
    ) AS step_conversion_pct,

    ROUND(
        (1 - SAFE_DIVIDE(sessions, previous_stage_sessions)) * 100,
        2
    ) AS step_dropoff_pct

FROM stage_comparison

ORDER BY stage_order;