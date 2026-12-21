SELECT
    device.category AS device_category,
    traffic_source.source AS acquisition_source,
    traffic_source.medium AS acquisition_medium,

    COUNT(*) AS total_events,

    COUNT(DISTINCT user_pseudo_id)
        AS unique_users,

    COUNTIF(event_name = 'purchase')
        AS purchase_events

FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
    device_category,
    acquisition_source,
    acquisition_medium
ORDER BY
    total_events DESC;