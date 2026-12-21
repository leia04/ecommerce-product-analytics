WITH event_keys AS (
    SELECT
        user_pseudo_id,
        event_timestamp,
        event_name,
        COUNT(*) AS record_count
    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    GROUP BY
        user_pseudo_id,
        event_timestamp,
        event_name
)

SELECT
    COUNT(*) AS distinct_event_keys,

    COUNTIF(record_count > 1)
        AS repeated_event_keys,

    SUM(record_count - 1)
        AS potential_duplicate_records,

    ROUND(
        SAFE_DIVIDE(
            SUM(record_count - 1),
            SUM(record_count)
        ) * 100,
        4
    ) AS potential_duplicate_pct

FROM
    event_keys;