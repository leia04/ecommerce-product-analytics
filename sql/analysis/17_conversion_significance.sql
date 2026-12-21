-- User-level two-proportion Z-test
-- Purchase-event conversion
-- Two-sided hypothesis tests

WITH sessions AS (

    SELECT
        user_pseudo_id,
        device_category,
        purchased,

        CASE
            WHEN LOWER(acquisition_medium) = 'organic'
                THEN 'Organic Search'
            WHEN LOWER(acquisition_source) = '(direct)'
                THEN 'Direct'
            WHEN LOWER(acquisition_medium) = 'referral'
                THEN 'Referral'
            WHEN LOWER(acquisition_medium) IN (
                'cpc', 'ppc', 'paidsearch'
            )
                THEN 'Paid Search'
            ELSE 'Other / Unknown'
        END AS channel

    FROM
        `river-lantern-518421-d8.ecommerce_analytics.fct_sessions`
),

user_metrics AS (

    SELECT
        user_pseudo_id,

        COUNT(DISTINCT device_category)
            AS device_count,

        COUNT(DISTINCT channel)
            AS channel_count,

        MIN(device_category) AS device_category,
        MIN(channel) AS channel,

        LOGICAL_OR(purchased) AS converted

    FROM sessions

    GROUP BY user_pseudo_id
),

group_metrics AS (

    SELECT
        'Device' AS comparison_type,
        device_category AS group_name,
        COUNT(*) AS users,
        COUNTIF(converted) AS converted_users

    FROM user_metrics

    WHERE device_count = 1
        AND device_category IN ('mobile', 'desktop')

    GROUP BY device_category

    UNION ALL

    SELECT
        'Acquisition' AS comparison_type,
        channel AS group_name,
        COUNT(*) AS users,
        COUNTIF(converted) AS converted_users

    FROM user_metrics

    WHERE channel_count = 1
        AND channel IN (
            'Referral', 'Organic Search'
        )

    GROUP BY channel
),

comparison_pairs AS (

    SELECT
        a.comparison_type,

        a.group_name AS group_a,
        b.group_name AS group_b,

        a.users AS n_a,
        b.users AS n_b,

        a.converted_users AS x_a,
        b.converted_users AS x_b,

        SAFE_DIVIDE(
            a.converted_users, a.users
        ) AS p_a,

        SAFE_DIVIDE(
            b.converted_users, b.users
        ) AS p_b,

        SAFE_DIVIDE(
            a.converted_users + b.converted_users,
            a.users + b.users
        ) AS pooled_p

    FROM group_metrics AS a

    JOIN group_metrics AS b
        ON a.comparison_type = b.comparison_type

    WHERE
        (a.group_name = 'mobile'
         AND b.group_name = 'desktop')

        OR

        (a.group_name = 'Referral'
         AND b.group_name = 'Organic Search')
),

standard_errors AS (

    SELECT
        *,

        SQRT(
            pooled_p * (1 - pooled_p)
            * (1.0 / n_a + 1.0 / n_b)
        ) AS pooled_se,

        SQRT(
            p_a * (1 - p_a) / n_a
            + p_b * (1 - p_b) / n_b
        ) AS unpooled_se,

        LEAST(
            n_a * pooled_p,
            n_a * (1 - pooled_p),
            n_b * pooled_p,
            n_b * (1 - pooled_p)
        ) AS min_expected_count

    FROM comparison_pairs
),

test_statistics AS (

    SELECT
        *,

        SAFE_DIVIDE(
            p_a - p_b,
            pooled_se
        ) AS z_score

    FROM standard_errors
)

SELECT
    comparison_type,
    group_a,
    group_b,

    n_a AS users_a,
    n_b AS users_b,

    x_a AS converted_users_a,
    x_b AS converted_users_b,

    ROUND(p_a * 100, 4)
        AS conversion_rate_a_pct,

    ROUND(p_b * 100, 4)
        AS conversion_rate_b_pct,

    ROUND((p_a - p_b) * 100, 4)
        AS difference_pp,

    ROUND(
        SAFE_DIVIDE(p_a - p_b, p_b) * 100,
        2
    ) AS relative_lift_pct,

    ROUND(z_score, 4) AS z_score,

    ROUND(
        (p_a - p_b - 1.96 * unpooled_se) * 100,
        4
    ) AS ci_lower_pp,

    ROUND(
        (p_a - p_b + 1.96 * unpooled_se) * 100,
        4
    ) AS ci_upper_pp,

    ROUND(min_expected_count, 2)
        AS min_expected_count,

    CASE
        WHEN min_expected_count < 10
            OR z_score IS NULL
            THEN 'Test assumptions not satisfied'

        WHEN ABS(z_score) >= 1.96
            THEN 'Reject H0'

        ELSE 'Fail to reject H0'

    END AS test_result,

    CASE
        WHEN min_expected_count < 10
            OR z_score IS NULL
            THEN 'Test assumptions not satisfied'

        WHEN ABS(z_score) >= 2.2414
            THEN 'Significant after Bonferroni correction'

        ELSE 'Not significant after correction'

    END AS adjusted_test_result

FROM test_statistics

ORDER BY comparison_type;