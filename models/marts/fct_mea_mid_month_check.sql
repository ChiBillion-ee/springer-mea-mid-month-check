{{ config(materialized='table') }}

WITH params AS (
    SELECT toDate('{{ var("as_of_date", run_started_at.strftime("%Y-%m-%d")) }}') AS as_of_date
),

target_period AS (
    SELECT
        t.unit,
        t.reporting_month,
        t.data_item,
        t.monthly_target,
        p.as_of_date,
        dateDiff('day', t.reporting_month, p.as_of_date) + 1 AS days_passed,
        toDayOfMonth(toLastDayOfMonth(t.reporting_month)) AS days_in_month
    FROM {{ ref('stg_mea_targets') }} t
    CROSS JOIN params p
    WHERE t.reporting_month = toStartOfMonth(p.as_of_date)
      AND p.as_of_date >= t.reporting_month
),

actuals_to_date AS (
    SELECT
        unit,
        toStartOfMonth(activity_date) AS reporting_month,
        data_item,
        sum(actual_value) AS actual_so_far
    FROM {{ ref('stg_daily_actuals') }}
    GROUP BY
        unit,
        reporting_month,
        data_item
),

joined AS (
    SELECT
        t.unit,
        t.reporting_month,
        t.data_item,
        t.monthly_target,
        t.as_of_date,
        t.days_passed,
        t.days_in_month,
        round(
            t.monthly_target * t.days_passed / t.days_in_month,
            1
        ) AS expected_so_far,
        coalesce(a.actual_so_far, 0) AS actual_so_far
    FROM target_period t
    LEFT JOIN actuals_to_date a
        ON t.unit = a.unit
       AND t.reporting_month = a.reporting_month
       AND t.data_item = a.data_item
),

final AS (
    SELECT
        *,
        round(actual_so_far - expected_so_far, 1) AS gap
    FROM joined
)

SELECT
    unit,
    reporting_month,
    data_item,
    monthly_target,
    as_of_date,
    days_passed,
    days_in_month,
    expected_so_far,
    actual_so_far,
    gap,
    CASE
        WHEN actual_so_far = 0 THEN 'no_actual'
        WHEN actual_so_far >= expected_so_far THEN 'on_track'
        ELSE 'behind'
    END AS status
FROM final
