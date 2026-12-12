# Recode values

Replaces values in columns using a mapping (e.g., for a category that is
labelled differently in some periods). Mappings under a period key
(e.g., "2026-10") apply to that period only, after the global mappings.

## Usage

``` r
recode_values(df, recode_config, period = NULL)
```

## Arguments

- df:

  Tibble, specifying data with columns to recode

- recode_config:

  Named list, specifying for each column a mapping of
  `new_value: old_value` (e.g., list(variable_a = list(None = "null")))

- period:

  Character, specifying the period being processed (e.g., "2026-10"), or
  NULL to apply global mappings only

## Value

Tibble with recoded values
