-- Purchase-level analytical fact table
-- Grain: one row per user-transaction key

CREATE OR REPLACE TABLE
    `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

CLUSTER BY user_pseudo_id, quality_status

AS

WITH purchase_groups AS (

    SELECT
        purchase_key,
        user_pseudo_id,
        transaction_id,

        MIN(event_date) AS purchase_date,

        MIN(event_timestamp)
            AS purchase_timestamp,

        COUNT(*) AS purchase_event_count,

        COUNT(DISTINCT session_key)
            AS distinct_session_count,

        COUNT(DISTINCT purchase_revenue_usd)
            AS distinct_revenue_count,

        COUNT(DISTINCT total_item_quantity)
            AS distinct_quantity_count,

        COUNTIF(purchase_revenue_usd IS NULL)
            AS missing_revenue_count,

        COUNTIF(purchase_revenue_usd <= 0)
            AS nonpositive_revenue_count,

        COUNTIF(total_item_quantity IS NULL)
            AS missing_quantity_count,

        MIN(purchase_revenue_usd)
            AS min_revenue_usd,

        MAX(purchase_revenue_usd)
            AS max_revenue_usd,

        SUM(purchase_revenue_usd)
            AS raw_revenue_usd,

        MAX(total_item_quantity)
            AS item_quantity,

        ARRAY_AGG(
            STRUCT(
                session_key,
                device_category,
                country,
                acquisition_source,
                acquisition_medium
            )
            ORDER BY event_timestamp, session_key
            LIMIT 1
        )[OFFSET(0)] AS first_observed

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.stg_events`

    WHERE
        is_purchase
        AND purchase_key IS NOT NULL

    GROUP BY
        purchase_key,
        user_pseudo_id,
        transaction_id
),

classified_purchases AS (

    SELECT
        *,

        CASE
            WHEN missing_revenue_count > 0
                THEN 'missing_revenue'

            WHEN distinct_revenue_count > 1
                THEN 'revenue_conflict'

            WHEN nonpositive_revenue_count > 0
                THEN 'nonpositive_revenue'

            WHEN missing_quantity_count > 0
                THEN 'missing_quantity'

            WHEN distinct_quantity_count > 1
                THEN 'quantity_conflict'

            WHEN purchase_event_count > 1
                THEN 'consistent_repeat'

            ELSE 'unique_purchase'

        END AS quality_status

    FROM purchase_groups
)

SELECT
    * EXCEPT(first_observed),

    first_observed.session_key AS session_key,
    first_observed.device_category AS device_category,
    first_observed.country AS country,
    first_observed.acquisition_source AS acquisition_source,
    first_observed.acquisition_medium AS acquisition_medium,

    quality_status IN (
        'unique_purchase',
        'consistent_repeat'
    ) AS is_valid_purchase,

    CASE
        WHEN quality_status IN (
            'unique_purchase',
            'consistent_repeat'
        )
        THEN max_revenue_usd

        ELSE NULL

    END AS validated_revenue_usd

FROM classified_purchases;