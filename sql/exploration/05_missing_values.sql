SELECT
    COUNT(*) AS total_events,

    COUNTIF(user_pseudo_id IS NULL)
        AS missing_user_id,

    COUNTIF(event_timestamp IS NULL)
        AS missing_timestamp,

    COUNTIF(event_name IS NULL)
        AS missing_event_name,

    COUNTIF(device.category IS NULL)
        AS missing_device,

    COUNTIF(geo.country IS NULL)
        AS missing_country,

    COUNTIF(traffic_source.source IS NULL)
        AS missing_traffic_source,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(user_pseudo_id IS NULL),
            COUNT(*)
        ) * 100,
        4
    ) AS missing_user_id_pct

FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';