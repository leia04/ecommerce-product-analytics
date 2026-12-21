WITH purchase_data AS (
    SELECT
        user_pseudo_id,

        CASE
            WHEN LOWER(TRIM(ecommerce.transaction_id))
                IN ('', '(not set)', '<null>')
            THEN NULL
            ELSE TRIM(ecommerce.transaction_id)
        END AS transaction_id,

        ecommerce.purchase_revenue_in_usd
            AS revenue_usd

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND event_name = 'purchase'
)

SELECT
    COUNT(*) AS purchase_events,

    COUNT(DISTINCT user_pseudo_id)
        AS purchasing_users,

    COUNT(DISTINCT transaction_id)
        AS distinct_transaction_ids,

    COUNTIF(transaction_id IS NULL)
        AS missing_transaction_id,

    COUNT(transaction_id)
        - COUNT(DISTINCT transaction_id)
        AS repeated_transaction_id_records,

    COUNTIF(revenue_usd IS NULL)
        AS missing_revenue,

    COUNTIF(revenue_usd < 0)
        AS negative_revenue,

    ROUND(SUM(revenue_usd), 2)
        AS raw_purchase_revenue_usd

FROM
    purchase_data;