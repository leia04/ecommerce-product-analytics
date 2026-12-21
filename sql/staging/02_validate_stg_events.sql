-- Validate staging table against raw dataset

SELECT
    COUNT(*) AS total_events,

    COUNT(DISTINCT user_pseudo_id)
        AS total_users,

    COUNT(DISTINCT session_key)
        AS total_sessions,

    COUNTIF(is_purchase)
        AS purchase_events,

    COUNTIF(
        is_purchase AND transaction_id IS NULL
    ) AS missing_transaction_ids,

    COUNT(DISTINCT purchase_key)
        AS distinct_purchase_keys,

    COUNTIF(session_key IS NULL)
        AS missing_session_keys,

    ROUND(
        SUM(
            CASE
                WHEN is_purchase
                THEN purchase_revenue_usd
                ELSE 0
            END
        ),
        2
    ) AS raw_revenue_usd,

    MIN(event_date) AS start_date,
    MAX(event_date) AS end_date

FROM
    `river-lantern-518421-d8.ecommerce_analytics.stg_events`;