WITH events AS (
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
),

sessions AS (
    SELECT
        user_pseudo_id,
        ga_session_id,
        COUNTIF(event_name = 'session_start') AS start_events
    FROM events
    WHERE
        user_pseudo_id IS NOT NULL
        AND ga_session_id IS NOT NULL
    GROUP BY
        user_pseudo_id,
        ga_session_id
)

SELECT
    COUNT(*) AS total_sessions,
    COUNTIF(start_events = 0) AS sessions_without_start,
    COUNTIF(start_events = 1) AS sessions_with_one_start,
    COUNTIF(start_events > 1) AS sessions_with_multiple_starts,
    SUM(start_events) AS total_start_events
FROM sessions;