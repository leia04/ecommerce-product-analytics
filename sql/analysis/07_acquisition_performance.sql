-- First-user acquisition channel performance

WITH user_sources AS (

    SELECT
        user_pseudo_id,
        traffic_source.source AS source,
        traffic_source.medium AS medium

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND user_pseudo_id IS NOT NULL

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY user_pseudo_id
        ORDER BY event_timestamp, event_name,
                 traffic_source.source,
                 traffic_source.medium
    ) = 1
),

user_channels AS (

    SELECT
        user_pseudo_id,

        CASE
            WHEN LOWER(medium) = 'organic'
                THEN 'Organic Search'

            WHEN LOWER(medium) IN (
                'cpc', 'ppc', 'paidsearch'
            )
                THEN 'Paid Search'

            WHEN source = '(direct)'
                AND medium = '(none)'
                THEN 'Direct'

            WHEN LOWER(medium) = 'referral'
                THEN 'Referral'

            WHEN LOWER(medium) = 'email'
                THEN 'Email'

            WHEN LOWER(medium) IN (
                'social', 'social-network',
                'social-media', 'sm'
            )
                THEN 'Social'

            ELSE 'Other / Unknown'

        END AS channel

    FROM user_sources
),

session_metrics AS (

    SELECT
        COALESCE(c.channel, 'Other / Unknown')
            AS channel,

        COUNT(*) AS sessions,

        COUNT(DISTINCT s.user_pseudo_id)
            AS users,

        COUNTIF(s.purchased)
            AS purchasing_sessions,

        COUNT(DISTINCT IF(
            s.purchased,
            s.user_pseudo_id,
            NULL
        )) AS purchasing_users

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions` s

    LEFT JOIN user_channels c
        USING (user_pseudo_id)

    GROUP BY channel
),

purchase_metrics AS (

    SELECT
        COALESCE(c.channel, 'Other / Unknown')
            AS channel,

        COUNT(*) AS orders,

        SUM(p.validated_revenue_usd)
            AS revenue

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases` p

    LEFT JOIN user_channels c
        USING (user_pseudo_id)

    WHERE p.is_valid_purchase

    GROUP BY channel
),

quality_metrics AS (

    SELECT
        COALESCE(c.channel, 'Other / Unknown')
            AS channel,

        COUNT(*) AS purchase_events,

        COUNTIF(e.purchase_key IS NULL)
            AS missing_id_events

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.stg_events` e

    LEFT JOIN user_channels c
        USING (user_pseudo_id)

    WHERE e.is_purchase

    GROUP BY channel
),

combined AS (

    SELECT
        s.*,

        COALESCE(p.orders, 0) AS orders,
        COALESCE(p.revenue, 0) AS revenue,
        COALESCE(q.purchase_events, 0)
            AS purchase_events,
        COALESCE(q.missing_id_events, 0)
            AS missing_id_events

    FROM session_metrics s

    LEFT JOIN purchase_metrics p
        USING (channel)

    LEFT JOIN quality_metrics q
        USING (channel)
)

SELECT
    channel,
    users,
    sessions,

    ROUND(
        SAFE_DIVIDE(
            sessions,
            SUM(sessions) OVER ()
        ) * 100, 2
    ) AS traffic_share_pct,

    purchasing_users,
    purchasing_sessions,
    orders,

    ROUND(revenue, 2)
        AS revenue_usd,

    ROUND(
        SAFE_DIVIDE(
            revenue,
            SUM(revenue) OVER ()
        ) * 100, 2
    ) AS revenue_share_pct,

    ROUND(
        SAFE_DIVIDE(
            purchasing_sessions, sessions
        ) * 100, 2
    ) AS session_conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            purchasing_users, users
        ) * 100, 2
    ) AS user_conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(revenue, orders), 2
    ) AS average_order_value,

    ROUND(
        SAFE_DIVIDE(revenue, sessions), 2
    ) AS revenue_per_session,

    ROUND(
        SAFE_DIVIDE(revenue, users), 2
    ) AS revenue_per_user,

    ROUND(
        SAFE_DIVIDE(
            missing_id_events, purchase_events
        ) * 100, 2
    ) AS missing_transaction_rate_pct

FROM combined

ORDER BY revenue_usd DESC;