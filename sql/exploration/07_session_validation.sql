WITH session_data AS (
    SELECT
        user_pseudo_id,
        event_name,

        (
            SELECT ANY_VALUE(value.int_value)
            FROM UNNEST(event_params)
            WHERE key = 'ga_session_id'
        ) AS ga_session_id

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)

SELECT
    COUNT(*) AS total_events,

    COUNTIF(ga_session_id IS NULL)
        AS missing_session_id,

    COUNT(DISTINCT ga_session_id)
        AS distinct_session_ids,

    COUNT(DISTINCT
        CONCAT(
            user_pseudo_id,
            '-',
            CAST(ga_session_id AS STRING)
        )
    ) AS unique_sessions,

    COUNTIF(event_name = 'session_start')
        AS session_start_events

FROM
    session_data;