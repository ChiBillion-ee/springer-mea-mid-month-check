SELECT
    unit,
    reporting_month,
    data_item,
    as_of_date,
    count() AS occurrences
FROM {{ ref('fct_mea_mid_month_check') }}
GROUP BY
    unit,
    reporting_month,
    data_item,
    as_of_date
HAVING occurrences > 1
