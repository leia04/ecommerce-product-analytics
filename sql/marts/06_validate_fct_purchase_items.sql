-- Validate product-level purchase data

WITH item_metrics AS (

    SELECT
        COUNT(*) AS total_item_rows,

        COUNT(DISTINCT purchase_key)
            AS orders_with_items,

        COUNT(DISTINCT item_id)
            AS unique_products,

        COUNT(DISTINCT item_category)
            AS unique_categories,

        SUM(quantity) AS total_quantity,

        SUM(item_revenue_usd)
            AS total_item_revenue_usd,

        COUNTIF(
            item_id IS NULL
            OR item_id IN ('', '(not set)')
        ) AS missing_item_id,

        COUNTIF(item_revenue_usd IS NULL)
            AS missing_item_revenue,

        COUNTIF(item_revenue_usd < 0)
            AS negative_item_revenue,

        COUNTIF(quantity IS NULL OR quantity <= 0)
            AS invalid_quantity

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchase_items`
),

order_metrics AS (

    SELECT
        COUNT(*) AS validated_orders,

        SUM(validated_revenue_usd)
            AS validated_order_revenue_usd,

        SUM(item_quantity)
            AS validated_item_quantity

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

    WHERE is_valid_purchase
)

SELECT
    i.*,
    o.*,

    validated_orders - orders_with_items
        AS orders_without_items,

    validated_item_quantity - total_quantity
        AS quantity_difference,

    ROUND(
        validated_order_revenue_usd
        - total_item_revenue_usd, 2
    ) AS revenue_difference_usd,

    ROUND(
        SAFE_DIVIDE(
            orders_with_items,
            validated_orders
        ) * 100, 2
    ) AS order_coverage_pct

FROM item_metrics i

CROSS JOIN order_metrics o;