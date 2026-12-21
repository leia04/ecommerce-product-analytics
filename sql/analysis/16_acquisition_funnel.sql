-- First-user acquisition channel sequential funnel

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

session_channels AS (

    SELECT
        session_key,

        CASE
            WHEN LOWER(acquisition_medium) = 'organic'
                THEN 'Organic Search'

            WHEN LOWER(acquisition_source) = '(direct)'
                THEN 'Direct'

            WHEN LOWER(acquisition_medium) = 'referral'
                THEN 'Referral'

            WHEN LOWER(acquisition_medium) IN (
                'cpc', 'ppc', 'paidsearch'
            )
                THEN 'Paid Search'

            ELSE 'Other / Unknown'

        END AS channel

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`
),

channel_counts AS (

    SELECT
        COALESCE(s.channel, 'Other / Unknown')
            AS channel,

        COUNT(*) AS total_sessions,

        COUNTIF(p.view_time IS NOT NULL)
            AS view_sessions,

        COUNTIF(p.cart_time IS NOT NULL)
            AS cart_sessions,

        COUNTIF(p.checkout_time IS NOT NULL)
            AS checkout_sessions,

        COUNTIF(p.shipping_time IS NOT NULL)
            AS shipping_sessions,

        COUNTIF(p.payment_time IS NOT NULL)
            AS payment_sessions,

        COUNTIF(p.purchase_time IS NOT NULL)
            AS purchase_sessions

    FROM purchase AS p

    LEFT JOIN session_channels AS s
        ON p.session_key = s.session_key

    GROUP BY channel
)

SELECT
    channel,
    total_sessions,

    ROUND(
        SAFE_DIVIDE(
            total_sessions,
            SUM(total_sessions) OVER ()
        ) * 100,
        2
    ) AS traffic_share_pct,

    view_sessions,
    cart_sessions,
    checkout_sessions,
    shipping_sessions,
    payment_sessions,
    purchase_sessions,

    ROUND(
        SAFE_DIVIDE(view_sessions, total_sessions) * 100,
        2
    ) AS session_to_view_pct,

    ROUND(
        SAFE_DIVIDE(cart_sessions, view_sessions) * 100,
        2
    ) AS view_to_cart_pct,

    ROUND(
        SAFE_DIVIDE(checkout_sessions, cart_sessions) * 100,
        2
    ) AS cart_to_checkout_pct,

    ROUND(
        SAFE_DIVIDE(shipping_sessions, checkout_sessions) * 100,
        2
    ) AS checkout_to_shipping_pct,

    ROUND(
        SAFE_DIVIDE(payment_sessions, shipping_sessions) * 100,
        2
    ) AS shipping_to_payment_pct,

    ROUND(
        SAFE_DIVIDE(purchase_sessions, payment_sessions) * 100,
        2
    ) AS payment_to_purchase_pct,

    ROUND(
        SAFE_DIVIDE(purchase_sessions, total_sessions) * 100,
        2
    ) AS overall_conversion_pct

FROM channel_counts

ORDER BY total_sessions DESC;