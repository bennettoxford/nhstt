# Get started

The `nhstt` package gives you tidy, analysis-ready data from the public
NHS Talking Therapies (NHS TT) reports in England.

## Installation

Install the package from GitHub:

``` r

# install.packages("pak")
pak::pak("bennettoxford/nhstt")
```

On Windows, you may also need the version of
[Rtools](https://cran.r-project.org/bin/windows/Rtools/) that matches
your version of R.

## Load the data

There are monthly, quarterly, and annual datasets, each with its own
`get_*()` function. Use `periods` to get only the reporting periods you
need:

``` r

library(nhstt)
library(dplyr)

df_annual <- get_measures_annual(periods = c("2024-25", "2025-26"))

df_annual
#> # A tibble: 1,055,516 × 12
#>    reporting_period start_date end_date   org_type org_code org_name variable_type variable_a variable_b measure_name         measure_statistic  value
#>    <chr>            <date>     <date>     <chr>    <chr>    <chr>    <chr>         <chr>      <chr>      <chr>                <chr>              <dbl>
#>  1 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       referrals_received   count             1.81e6
#>  2 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       finished_course_tre… count             6.75e5
#>  3 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       at_caseness          count             6.43e5
#>  4 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       not_at_caseness      count             3.05e4
#>  5 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       improvement          count             4.58e5
#>  6 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       improvement          percentage        6.78e1
#>  7 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       deterioration        count             4.02e4
#>  8 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       deterioration        percentage        6   e0
#>  9 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       no_reliable_change   count             1.68e5
#> 10 2025-26          2025-04-01 2026-03-31 England  All      All      Total         NULL       NULL       no_reliable_change   percentage        2.5 e1
#> # ℹ 1,055,506 more rows
```

Files are stored locally after the first download. By default you get
the latest data version that your installed package knows about. Update
the package to get newer data. Set the data version to keep your
analysis reproducible:

``` r

available_versions("measures_annual")
#> [1] "0.5.0" "0.4.0" "0.3.0" "0.2.0"

df_annual <- get_measures_annual(
  periods = c("2024-25", "2025-26"),
  version = "0.5.0"
)
```

Use
[`cache_clear()`](https://bennettoxford.github.io/nhstt/reference/cache_clear.md)
to remove all stored files.

## Get referrals in England

The data has one row for each measure, organisation, and breakdown.
Filter it to get the number of referrals received in England:

``` r

df_annual |>
  filter(
    org_type == "England",
    variable_type == "Total",
    measure_name == "referrals_received"
  ) |>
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
#> # A tibble: 2 × 8
#>   reporting_period org_type variable_type variable_a variable_b measure_name       measure_statistic   value
#>   <chr>            <chr>    <chr>         <chr>      <chr>      <chr>              <chr>               <dbl>
#> 1 2025-26          England  Total         NULL       NULL       referrals_received count             1813303
#> 2 2024-25          England  Total         NULL       NULL       referrals_received count             1813432
```

## Next steps

NHS TT publications:

- [Monthly
  data](https://bennettoxford.github.io/nhstt/articles/monthly-data.md)
- [Quarterly
  data](https://bennettoxford.github.io/nhstt/articles/quarterly-data.md)
- [Annual
  data](https://bennettoxford.github.io/nhstt/articles/annual-data.md)

Metadata:

- [NHS TT
  providers](https://bennettoxford.github.io/nhstt/articles/providers.md)

Data quality reports:

- [Submission
  history](https://bennettoxford.github.io/nhstt/articles/submission-history.md)
- [Differences across reporting
  periods](https://bennettoxford.github.io/nhstt/articles/reporting-period-differences.md)

How-to guides:

- [Analyse treatment end
  codes](https://bennettoxford.github.io/nhstt/articles/monthly-treatment-end-codes.md)
- [Compare reliable recovery by age
  group](https://bennettoxford.github.io/nhstt/articles/quarterly-reliable-recovery-by-age.md)
- [Compare referrals and finished treatments by
  region](https://bennettoxford.github.io/nhstt/articles/annual-referrals-by-region.md)
