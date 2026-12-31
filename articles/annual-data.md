# Annual data

The annual data has three datasets for NHS Talking Therapies (NHS TT) in
England:

- [`get_measures_annual()`](https://bennettoxford.github.io/nhstt/reference/get_measures_annual.md)
  for key measures, 2012-13 to 2025-26
- [`get_proms_annual()`](https://bennettoxford.github.io/nhstt/reference/get_proms_annual.md)
  for patient-reported outcome measures (PROMs) by therapy type, 2019-20
  to 2025-26
- [`get_therapy_position_annual()`](https://bennettoxford.github.io/nhstt/reference/get_therapy_position_annual.md)
  for the position of therapy types in the referral pathway, 2019-20 to
  2025-26

## Key measures

The key measures include referrals, finished courses of treatment, and
outcomes, with demographic and clinical breakdowns. See [Annual
measures](https://bennettoxford.github.io/nhstt/articles/annual-measures.md)
for the measures and breakdowns in the latest report.

| Column | Description |
|:---|:---|
| `reporting_period` | NHS financial year (e.g., `2025-26`) |
| `start_date` | Start date of the reporting period |
| `end_date` | End date of the reporting period |
| `org_type` | Organisation level (e.g., `England`, `Commissioning Region`, or `Provider`) |
| `org_code`, `org_name` | Code and name of the organisation, `All` for England |
| `variable_type` | Type of breakdown (e.g., `Age Group`), `Total` for all records |
| `variable_a` | Group, `NULL` for `Total` |
| `variable_b` | Sub-group, `NULL` if there is none |
| `measure_name` | Measure name (e.g., `reliable_recovery`) |
| `measure_statistic` | Type of value, `count` or `percentage` |
| `value` | Value of the measure, `NA` if not published |

Table 1: Columns in the annual key measures.

Get the percentage of referrals that reliably recovered in England in
the last three years:

``` r

library(nhstt)
library(dplyr)

df_annual <- get_measures_annual()

df_annual |>
  filter(
    org_type == "England",
    variable_type == "Total",
    measure_name == "reliable_recovery",
    measure_statistic == "percentage"
  ) |>
  slice_max(end_date, n = 3) |>
  select(
    reporting_period,
    org_type,
    variable_type,
    variable_a,
    variable_b,
    measure_name,
    measure_statistic,
    value
  )
#> # A tibble: 3 × 8
#>   reporting_period org_type variable_type variable_a variable_b measure_name      measure_statistic value
#>   <chr>            <chr>    <chr>         <chr>      <chr>      <chr>             <chr>             <dbl>
#> 1 2025-26          England  Total         NULL       NULL       reliable_recovery percentage         47.3
#> 2 2024-25          England  Total         NULL       NULL       reliable_recovery percentage         47.5
#> 3 2023-24          England  Total         NULL       NULL       reliable_recovery percentage         47.1
```

See [Compare referrals and finished treatments by
region](https://bennettoxford.github.io/nhstt/articles/annual-referrals-by-region.md)
for a worked example.

## Patient-reported outcomes

This dataset has the same columns as the key measures and adds
`measure_time`:

- `variable_type` is always `PROMs`
- `variable_a` is the problem descriptor (e.g., `Depression`)
- `variable_b` is the therapy type (e.g., `Guided Self Help (Book)`)
- `measure_name` includes the questionnaires `phq`, `gad`, and `wsas`
- `measure_statistic` also includes `mean`, `sd`, and `effect_size`
- `measure_time` is the `start` or `end` of treatment for questionnaire
  scores

## Therapy positions

This dataset has the same columns as the key measures, but only covers
England. It counts the courses of therapy for each therapy type
(`variable_a`) and position in the referral pathway (`measure_name`,
from `position_1` to `position_4`). The `variable_type` is always
`therapy_type`.

## Notes

- For 2012-13 to 2016-17, the key measures only have totals for England.
- 2012-13 only counts referrals received in that year, so do not compare
  it with later years.
- Below England level, all counts are multiples of 5 and the smallest
  is 5. Adding them up will not match the total for England.
- Organisation levels change over time. Clinical commissioning groups
  (CCGs) are available until 2021-22 and sub-ICBs from 2022-23.
- There is no sub-ICB data for 2024-25. NHS England plans to [add it to
  the
  report](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports/2024-25).

## Resources

- [NHS Talking Therapies Annual
  Reports](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports)
  with the reports and raw data for each reporting period
