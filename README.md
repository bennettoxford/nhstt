
<!-- README.md is generated from README.Rmd. Please edit that file -->

# nhstt <a href="https://bennettoxford.github.io/nhstt/"><img src="man/figures/logo.png" align="right" height="139" alt="nhstt website" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/bennettoxford/nhstt/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/bennettoxford/nhstt/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/bennettoxford/nhstt/graph/badge.svg)](https://app.codecov.io/gh/bennettoxford/nhstt)
<!-- badges: end -->

## Overview

The `nhstt` package provides tidy, analysis-ready data from the public
NHS Talking Therapies for anxiety and depression (NHS TT) reports in
England. You can start working with the data now, see the [Get
started](https://bennettoxford.github.io/nhstt/articles/nhstt.html)
guide.

## Available datasets

Load the data in R with the `get_*()` functions, or download it as
[Parquet](https://parquet.apache.org/) files with the links in the *Data
version* column.

### NHS TT publications

| Function | First period | Last period | Periods | Data version |
|:---|:---|:---|---:|---:|
| `get_measures_monthly()` | 2021-01 | 2026-10 | 70 | [0.7.0](https://github.com/bennettoxford/nhstt/releases/download/measures-monthly-v0.7.0/measures_monthly.parquet) |
| `get_measures_quarterly()` | 2022-23-q2 | 2026-27-q2 | 17 | [0.3.0](https://github.com/bennettoxford/nhstt/releases/download/measures-quarterly-v0.3.0/measures_quarterly.parquet) |
| `get_measures_annual()` | 2012-13 | 2025-26 | 14 | [0.5.0](https://github.com/bennettoxford/nhstt/releases/download/measures-annual-v0.5.0/measures_annual.parquet) |
| `get_proms_annual()` | 2019-20 | 2025-26 | 7 | [0.3.0](https://github.com/bennettoxford/nhstt/releases/download/proms-annual-v0.3.0/proms_annual.parquet) |
| `get_therapy_position_annual()` | 2019-20 | 2025-26 | 7 | [0.2.0](https://github.com/bennettoxford/nhstt/releases/download/therapy-position-annual-v0.2.0/therapy_position_annual.parquet) |

### Metadata

| Function | First period | Last period | Periods | Data version |
|:---|:---|:---|---:|---:|
| `get_metadata_monthly()` | 2026-07 | 2026-07 | 1 | [0.2.0](https://github.com/bennettoxford/nhstt/releases/download/metadata-measures-monthly-v0.2.0/metadata_measures_monthly.parquet) |
| `get_metadata_measures_annual()` | 2024-25 | 2025-26 | 2 | [0.2.0](https://github.com/bennettoxford/nhstt/releases/download/metadata-measures-annual-v0.2.0/metadata_measures_annual.parquet) |
| `get_metadata_variables_annual()` | 2024-25 | 2025-26 | 2 | [0.2.0](https://github.com/bennettoxford/nhstt/releases/download/metadata-variables-annual-v0.2.0/metadata_variables_annual.parquet) |
| `get_metadata_providers()` | current | current | 1 | [0.3.0](https://github.com/bennettoxford/nhstt/releases/download/metadata-providers-v0.3.0/metadata_providers.parquet) |

Read more about the
[monthly](https://bennettoxford.github.io/nhstt/articles/monthly-data.html),
[quarterly](https://bennettoxford.github.io/nhstt/articles/quarterly-data.html),
and
[annual](https://bennettoxford.github.io/nhstt/articles/annual-data.html)
data, and the
[providers](https://bennettoxford.github.io/nhstt/articles/providers.html).

## Installation

Install the development version from GitHub:

``` r
# install.packages("pak")
pak::pak("bennettoxford/nhstt")
```

On Windows, you may also need the version of
[Rtools](https://cran.r-project.org/bin/windows/Rtools/) that matches
your version of R.

## Usage

``` r
library(nhstt)

# Load the latest data version
df_monthly <- get_measures_monthly()

# Load a specific data version
df_monthly <- get_measures_monthly(version = "0.7.0")
```

## For developers

See [DEVELOPERS.md](DEVELOPERS.md).

## Licence

### R package

The `nhstt` package is licensed under the [MIT License](LICENSE.md).

### NHS Talking Therapies data

All NHS Talking Therapies data is Copyright NHS England and licensed
under the [Open Government Licence
v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Contains public sector information licensed under the Open Government
Licence v3.0.
