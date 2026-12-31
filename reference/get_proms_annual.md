# Get annual patient-reported outcome measures (PROMs)

Get the mean and standard deviation (SD) of annual patient-reported
outcome measures, broken down by therapy type, problem descriptor, and
provider.

## Usage

``` r
get_proms_annual(periods = NULL, use_cache = TRUE, version = NULL)
```

## Source

NHS England. [NHS Talking Therapies for Anxiety and Depression Annual
Reports](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports)

## Arguments

- periods:

  Character vector, specifying periods (e.g., "2023-24", "2024-25"). If
  NULL (default), returns all available annual periods

- use_cache:

  Logical, specifying whether to use cached data if available. Default
  TRUE.

- version:

  Character, specifying a pinned data version (e.g., "0.1.0"). If NULL
  (default), the latest version is used. See
  [`available_versions()`](https://bennettoxford.github.io/nhstt/reference/available_versions.md).

## Value

Tibble with key measures data in long format

## Examples

``` r
if (FALSE) { # \dontrun{
# Get all annual periods
proms_df <- get_proms_annual()

# Get specific annual periods
proms_df <- get_proms_annual(periods = c("2023-24", "2024-25"))

# Re-download to get the latest data version
proms_df <- get_proms_annual(use_cache = FALSE)

# Pin to a specific data version for reproducibility
proms_df <- get_proms_annual(version = "0.1.0")
} # }
```
