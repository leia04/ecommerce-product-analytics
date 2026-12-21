-- Dataset overview: event volume, users, and date range

SELECT
    COUNT(*) AS total_events,
    COUNT(DISTINCT user_pseudo_id) AS total_users,
    COUNT(DISTINCT event_name) AS event_types,
    MIN(event_date) AS start_date,
    MAX(event_date) AS end_date
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';
