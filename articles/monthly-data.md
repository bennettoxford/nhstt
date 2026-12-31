# Monthly data

[`get_measures_monthly()`](https://bennettoxford.github.io/nhstt/reference/get_measures_monthly.md)
returns the monthly activity and performance measures for NHS Talking
Therapies (NHS TT) in England, from January 2021 to October 2026.

## Dataset description

There is one row for each measure, organisation, and reporting period.
See the
[core](https://bennettoxford.github.io/nhstt/articles/monthly-measures-core.md)
and [Long-term
Condition](https://bennettoxford.github.io/nhstt/articles/monthly-measures-ltc.md)
measures for their descriptions.

| Column | Description |
|:---|:---|
| `reporting_period` | Month (e.g., `2026-10`) |
| `start_date` | Start date of the reporting period |
| `end_date` | End date of the reporting period |
| `group_type` | Organisation level, `England`, `CommissioningRegion`, `ICB`, `SubICB`, `Provider`, or `SubICB/Provider` |
| `org_code1`, `org_name1` | Code and name of the region, integrated care board (ICB), or sub-ICB, `all` for England and provider rows |
| `org_code2`, `org_name2` | Code and name of the provider, `all` for other rows |
| `measure_id` | Measure ID (e.g., `M001`) |
| `measure_name` | Measure name (e.g., `referrals_received`) |
| `measure_statistic` | Type of value, `count`, `percentage`, `mean`, `median`, `min`, or `max` |
| `value` | Value of the measure, `NA` if not published |

Table 1: Columns in the monthly data.

## Example

Get the number of referrals received (`M001`) in England in the last
three months:

``` r

library(nhstt)
library(dplyr)

df_monthly <- get_measures_monthly()

df_monthly |>
  filter(group_type == "England", measure_id == "M001") |>
  slice_max(end_date, n = 3) |>
  select(
    reporting_period,
    group_type,
    measure_id,
    measure_name,
    measure_statistic,
    value
  )
#> # A tibble: 3 × 6
#>   reporting_period group_type measure_id measure_name       measure_statistic  value
#>   <chr>            <chr>      <chr>      <chr>              <chr>              <dbl>
#> 1 2026-10          England    M001       referrals_received count             160715
#> 2 2026-09          England    M001       referrals_received count             163467
#> 3 2026-08          England    M001       referrals_received count             137214
```

See [Analyse treatment end
codes](https://bennettoxford.github.io/nhstt/articles/monthly-treatment-end-codes.md)
for a worked example.

## Notes

- Below England level, all counts are multiples of 5 and the smallest
  is 5. Adding them up will not match the total for England.
- About 72% of all values are `NA`, mostly in rows for a provider within
  a sub-ICB.
- Not all organisation levels are available for all periods. Regions
  start in April 2022, sub-ICBs in July 2022, and ICBs in September
  2026.
- The number of measures differs across reporting periods. The dataset
  has 0 of the 110 [Employment Advisor
  measures](https://bennettoxford.github.io/nhstt/articles/monthly-measures-ea.md).
- Monthly counts do not add up to the annual counts, see [Differences
  across reporting
  periods](https://bennettoxford.github.io/nhstt/articles/reporting-period-differences.md).

## Resources

- [NHS Talking Therapies Monthly
  Statistics](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-monthly-statistics-including-employment-advisors)
  with the reports and raw data for each reporting period
- [Data quality
  notes](https://digital.nhs.uk/binaries/content/assets/website-assets/data-and-information/datasets/nhs-talking-therapies/nhs_talking_therapies_dq_note-260327.xlsx)
  with known issues in some reporting periods and measures
