WITH purchases AS (
    SELECT
        user_pseudo_id,
        TRIM(ecommerce.transaction_id) AS transaction_id,
        ecommerce.purchase_revenue_in_usd AS revenue_usd,
        event_timestamp
    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND event_name = 'purchase'
        AND ecommerce.transaction_id IS NOT NULL
        AND LOWER(TRIM(ecommerce.transaction_id))
            NOT IN ('', '(not set)', '<null>')
),

transaction_groups AS (
    SELECT
        transaction_id,
        COUNT(*) AS record_count,
        COUNT(DISTINCT user_pseudo_id) AS user_count,
        COUNT(DISTINCT revenue_usd) AS revenue_count,
        MIN(revenue_usd) AS min_revenue,
        MAX(revenue_usd) AS max_revenue
    FROM purchases
    GROUP BY transaction_id
    HAVING COUNT(*) > 1
)

SELECT
    COUNT(*) AS repeated_transaction_groups,
    SUM(record_count) AS affected_purchase_events,
    SUM(record_count - 1) AS extra_records,
    COUNTIF(user_count > 1) AS conflicting_user_groups,
    COUNTIF(revenue_count > 1) AS conflicting_revenue_groups
FROM transaction_groups;