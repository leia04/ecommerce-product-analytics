WITH purchases AS (
    SELECT
        CASE
            WHEN ecommerce.transaction_id IS NULL
                OR LOWER(TRIM(ecommerce.transaction_id))
                    IN ('', '(not set)', '<null>')
            THEN 'Missing ID'
            ELSE 'Present ID'
        END AS transaction_status,

        ecommerce.purchase_revenue_in_usd AS revenue_usd

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND event_name = 'purchase'
)

SELECT
    transaction_status,
    COUNT(*) AS purchase_events,
    COUNTIF(revenue_usd = 0) AS zero_revenue_events,
    ROUND(SUM(revenue_usd), 2) AS total_revenue,
    ROUND(AVG(revenue_usd), 2) AS avg_event_revenue,

    ROUND(
        SAFE_DIVIDE(
            SUM(revenue_usd),
            SUM(SUM(revenue_usd)) OVER ()
        ) * 100,
        2
    ) AS revenue_share_pct

FROM purchases
GROUP BY transaction_status;