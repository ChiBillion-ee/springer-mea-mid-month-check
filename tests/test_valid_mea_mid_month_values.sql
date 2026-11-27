SELECT *
FROM {{ ref('fct_mea_mid_month_check') }}
WHERE actual_so_far < 0
   OR days_passed > days_in_month
   OR days_passed < 1
