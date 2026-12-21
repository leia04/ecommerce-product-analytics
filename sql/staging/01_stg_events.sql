-- Standardized GA4 event-level staging table
-- Grain: one row per event

CREATE OR REPLACE TABLE
    `river-lantern-518421-d8.ecommerce_analytics.stg_events`

CLUSTER BY event_name, user_pseudo_id

AS

WITH source_events AS (

    SELECT
        PARSE_DATE('%Y%m%d', event_date)
            AS event_date,

        TIMESTAMP_MICROS(event_timestamp)
            AS event_timestamp,

        event_name,
        user_pseudo_id,

        (
            SELECT ANY_VALUE(value.int_value)
            FROM UNNEST(event_params)
            WHERE key = 'ga_session_id'
        ) AS ga_session_id,

        (
            SELECT ANY_VALUE(value.int_value)
            FROM UNNEST(event_params)
            WHERE key = 'ga_session_number'
        ) AS ga_session_number,

        (
            SELECT ANY_VALUE(value.int_value)
            FROM UNNEST(event_params)
            WHERE key = 'engagement_time_msec'
        ) AS engagement_time_msec,

        device.category AS device_category,
        device.operating_system AS operating_system,

        geo.country AS country,

        traffic_source.source AS acquisition_source,
        traffic_source.medium AS acquisition_medium,
        traffic_source.name AS acquisition_campaign,

        CASE
            WHEN LOWER(TRIM(ecommerce.transaction_id))
                IN ('', '(not set)', '<null>')
            THEN NULL
            ELSE TRIM(ecommerce.transaction_id)
        END AS transaction_id,

        ecommerce.purchase_revenue_in_usd
            AS purchase_revenue_usd,

        ecommerce.total_item_quantity
            AS total_item_quantity

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)

SELECT
    *,

    CONCAT(
        user_pseudo_id,
        '-',
        CAST(ga_session_id AS STRING)
    ) AS session_key,

    CASE
        WHEN event_name = 'purchase'
            AND transaction_id IS NOT NULL
        THEN CONCAT(
            user_pseudo_id,
            '-',
            transaction_id
        )
        ELSE NULL
    END AS purchase_key,

    event_name = 'purchase' AS is_purchase

FROM source_events;