# Quarterly data

[`get_measures_quarterly()`](https://bennettoxford.github.io/nhstt/reference/get_measures_quarterly.md)
returns the quarterly measures for NHS Talking Therapies (NHS TT) in
England, from July 2022 to September 2026.

## Dataset description

The quarterly data uses the same measure IDs as the [monthly
data](https://bennettoxford.github.io/nhstt/articles/monthly-data.md)
and adds demographic and clinical breakdowns, such as age, ethnicity,
and religion. See [Quarterly
measures](https://bennettoxford.github.io/nhstt/articles/quarterly-measures.md)
for all measures and breakdowns.

| Column | Description |
|:---|:---|
| `reporting_period` | Quarter of the NHS financial year (e.g., `2026-27-q2`) |
| `start_date` | Start date of the reporting period |
| `end_date` | End date of the reporting period |
| `org_type` | Organisation level, `England`, `CommissioningRegion`, `ICB`, `SubICB`, `Provider`, or `SubICB-Provider` |
| `icb_code`, `icb_name` | Code and name of the integrated care board (ICB), or of the region for `CommissioningRegion` rows |
| `sub_icb_code`, `sub_icb_name` | Code and name of the sub-ICB |
| `provider_code`, `provider_name` | Code and name of the provider |
| `variable_type` | Type of breakdown (e.g., `Age Group`), `Total` for all records |
| `variable_a` | Group (e.g., `18 to 25`) |
| `variable_b` | Sub-group, `NA` if there is none |
| `measure_id` | Measure ID (e.g., `M001`) |
| `measure_name` | Measure name (e.g., `referrals_received`) |
| `measure_statistic` | Type of value, `count`, `percentage`, `mean`, or `median` |
| `value` | Value of the measure |

Table 1: Columns in the quarterly data.

## Example

Get the percentage of referrals that reliably recovered (`M195`) by age
group in England in the latest quarter:

``` r

library(nhstt)
library(dplyr)

df_quarterly <- get_measures_quarterly()

df_quarterly |>
  filter(
    reporting_period == max(reporting_period),
    org_type == "England",
    variable_type == "Age Group",
    measure_id == "M195"
  ) |>
  select(
    reporting_period,
    org_type,
    variable_type,
    variable_a,
    measure_id,
    measure_name,
    measure_statistic,
    value
  )
#> # A tibble: 6 × 8
#>   reporting_period org_type variable_type variable_a  measure_id measure_name      measure_statistic value
#>   <chr>            <chr>    <chr>         <chr>       <chr>      <chr>             <chr>             <dbl>
#> 1 2026-27-q2       England  Age Group     18 to 25    M195       reliable_recovery percentage         41.7
#> 2 2026-27-q2       England  Age Group     26 to 64    M195       reliable_recovery percentage         47.9
#> 3 2026-27-q2       England  Age Group     65 to 74    M195       reliable_recovery percentage         59  
#> 4 2026-27-q2       England  Age Group     75 to 89    M195       reliable_recovery percentage         61.7
#> 5 2026-27-q2       England  Age Group     90 and over M195       reliable_recovery percentage         50.5
#> 6 2026-27-q2       England  Age Group     Under 18    M195       reliable_recovery percentage         39.1
```

See [Compare reliable recovery by age
group](https://bennettoxford.github.io/nhstt/articles/quarterly-reliable-recovery-by-age.md)
for a worked example.

## Notes

- Quarters follow the NHS financial year, so `q1` is April to June.
- Below England level, all counts are multiples of 5 and the smallest
  is 5. Adding them up will not match the total for England.
- Regions are available from 2022-23-q4.
- Quarterly counts do not add up to the annual counts, see [Differences
  across reporting
  periods](https://bennettoxford.github.io/nhstt/articles/reporting-period-differences.md).

## Resources

- [NHS Talking Therapies Monthly
  Statistics](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-monthly-statistics-including-employment-advisors)
  with the reports and raw data for each reporting period
- [Data quality
  notes](https://digital.nhs.uk/binaries/content/assets/website-assets/data-and-information/datasets/nhs-talking-therapies/nhs_talking_therapies_dq_note-260327.xlsx)
  with known issues in some reporting periods and measures
