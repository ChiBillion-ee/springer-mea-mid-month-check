{{ config(materialized='view') }}

SELECT
    unit,
    toDate(activity_date) AS activity_date,
    data_item,
    sum(value) AS actual_value
FROM {{ source('mea_agreement', 'daily_actuals') }}
GROUP BY
    unit,
    activity_date,
    data_item
