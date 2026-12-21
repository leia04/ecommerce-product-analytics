-- Product-level purchase fact table
-- Grain: one item-array entry per validated purchase

CREATE OR REPLACE TABLE
    `river-lantern-518421-d8.ecommerce_analytics.fct_purchase_items`

CLUSTER BY item_category, item_id

AS

WITH raw_purchases AS (

    SELECT
        user_pseudo_id,

        CONCAT(
            user_pseudo_id,
            '-',
            ecommerce.transaction_id
        ) AS purchase_key,

        event_timestamp,

        ecommerce.purchase_revenue_in_usd
            AS event_revenue_usd,

        items

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'

        AND event_name = 'purchase'

        AND ecommerce.transaction_id IS NOT NULL

        AND ecommerce.transaction_id NOT IN (
            '', '(not set)'
        )
),

validated_purchases AS (

    SELECT
        purchase_key,
        purchase_date,
        validated_revenue_usd

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_purchases`

    WHERE is_valid_purchase
),

canonical_purchases AS (

    SELECT
        p.purchase_key,
        p.purchase_date,
        r.user_pseudo_id,
        r.items

    FROM validated_purchases p

    INNER JOIN raw_purchases r
        USING (purchase_key)

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY p.purchase_key

        ORDER BY
            CASE
                WHEN r.event_revenue_usd =
                     p.validated_revenue_usd
                THEN 0
                ELSE 1
            END,
            r.event_timestamp,
            TO_JSON_STRING(r.items)
    ) = 1
)

SELECT
    p.purchase_key,
    p.purchase_date,
    p.user_pseudo_id,

    item_offset AS item_line_number,

    i.item_id,
    i.item_name,
    i.item_brand,
    i.item_category,

    i.price_in_usd AS unit_price_usd,

    i.quantity AS quantity,

    i.item_revenue_in_usd AS item_revenue_usd

FROM canonical_purchases p

CROSS JOIN UNNEST(p.items) AS i
    WITH OFFSET AS item_offset;