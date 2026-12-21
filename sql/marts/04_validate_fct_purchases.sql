-- Validate purchase-level analytical model

SELECT
    COUNT(*) AS total_purchase_keys,

    COUNT(DISTINCT purchase_key)
        AS distinct_purchase_keys,

    SUM(purchase_event_count)
        AS original_purchase_events,

    COUNTIF(quality_status = 'unique_purchase')
        AS unique_purchases,

    COUNTIF(quality_status = 'consistent_repeat')
        AS consistent_repeat_groups,

    COUNTIF(distinct_revenue_count > 1)
        AS revenue_conflicts,

    COUNTIF(distinct_quantity_count > 1)
        AS quantity_conflicts,

    COUNTIF(distinct_session_count > 1)
        AS multiple_session_groups,

    COUNTIF(is_valid_purchase)
        AS validated_orders,

    COUNTIF(NOT is_valid_purchase)
        AS excluded_purchase_keys,

    SUM(
        IF(is_valid_purchase, purchase_event_count - 1, 0)
    ) AS deduplicated_records,

    ROUND(SUM(raw_revenue_usd), 2)
        AS raw_revenue_with_id,

    ROUND(SUM(validated_revenue_usd), 2)
        AS validated_revenue_usd,

    ROUND(
        SUM(
            IF(NOT is_valid_purchase, raw_revenue_usd, 0)
        ),
        2
    ) AS excluded_raw_revenue_usd,

    ROUND(
        SUM(
            IF(
                is_valid_purchase,
                raw_revenue_usd - validated_revenue_usd,
                0
            )
        ),
        2
    ) AS repeated_revenue_removed,

    ROUND(
        SAFE_DIVIDE(
            SUM(validated_revenue_usd),
            COUNTIF(is_valid_purchase)
        ),
        2
    ) AS average_order_value

FROM
    `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`;