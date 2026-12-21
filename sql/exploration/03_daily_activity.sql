-- Daily user activity and purchase events

SELECT
    PARSE_DATE('%Y%m%d', event_date) AS date,
    COUNT(*) AS total_events,
    COUNT(DISTINCT user_pseudo_id) AS active_users,
    COUNTIF(event_name = 'purchase') AS purchase_events
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
    date
ORDER BY
    date;
