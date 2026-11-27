{{ config(materialized='view') }}

SELECT
    unit,
    toDate(reporting_month) AS reporting_month,
    data_item,
    monthly_target
FROM {{ source('mea_agreement', 'mea_targets') }}
