# Springer Capital - MEA Mid-Month Performance Check

## Project Overview

This dbt project evaluates monthly MEA activity performance against assigned targets. It compares expected progress with actual activity recorded up to a selected reporting date.

The project uses ClickHouse as its data warehouse and dbt for data transformation and quality testing.

## Source Tables

Database: `default`

- `mea_targets`: Monthly targets by unit and activity.
- `daily_actuals`: Daily recorded activity by unit and activity.

## Project Models

### Staging
- `stg_mea_targets`: Prepares monthly target records.
- `stg_daily_actuals`: Prepares and aggregates daily actual records.

### Mart
- `fct_mea_mid_month_check`: Compares expected performance with actual performance as of a specified date.

## Performance Calculation

Expected performance is calculated as:

`Monthly Target * Days Passed / Days in Month`

Gap is calculated as:

`Actual So Far - Expected So Far`

Status classifications:

- `on_track`: Actual performance meets or exceeds expected performance.
- `behind`: Actual performance is below expected performance.
- `no_actual`: No activity has been recorded.

Only records within the selected reporting month and up to the reporting date are included.

## Validation

October 15, 2026:
- 3 models successfully built.
- 14 data tests passed.
- 0 errors.

October 31, 2026:
- 3 models successfully built.
- 14 data tests passed.
- 0 errors.

Total: 34 successful test executions across both builds.

## October 31 Results

| Unit | Target | Actual | Gap | Status |
|---|---:|---:|---:|---|
| Unit A | 40 | 25 | -15 | Behind |
| Unit B | 40 | 12 | -28 | Behind |
| Unit C | 40 | 0 | -40 | No Actual |

## Running the Project

Run the October 15 performance check:

`dbt build --vars '{"as_of_date": "2026-10-15"}'`

Run the October 31 performance check:

`dbt build --vars '{"as_of_date": "2026-10-31"}'`

## Technologies

- dbt Core
- ClickHouse
- SQL
- Docker
- PowerShell

## Conclusion

The project provides a repeatable approach for monitoring MEA activity performance, identifying units falling behind expected progress, and highlighting units with no recorded activity.
