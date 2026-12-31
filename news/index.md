# Changelog

## nhstt 0.10.0

- Improved documentation

## nhstt 0.9.5

- Added monthly data for August to October 2026, with the new integrated
  care board (ICB) level
- Added quarterly data for 2026-27 Q2

## nhstt 0.9.4

- Tidied provider names

## nhstt 0.9.3

- Added annual data for 2012-13 to 2016-17
- Added pages for providers and submission history

## nhstt 0.9.2

- Added a how-to guide for quarterly data

## nhstt 0.9.1

- Added annual data for 2025-26
- Added a page on differences across reporting periods
- Added a logo

## nhstt 0.9.0

- Added
  [`get_measures_quarterly()`](https://bennettoxford.github.io/nhstt/reference/get_measures_quarterly.md)
  with data from 2022-23 Q2
- Added monthly data for June and July 2026
- Added the ICB level to the annual measures

## nhstt 0.8.1

- Added monthly data for April and May 2026
- Fixed the filters for the monthly measures
- Renamed `get_therapy_annual()` back to
  [`get_therapy_position_annual()`](https://bennettoxford.github.io/nhstt/reference/get_therapy_position_annual.md)

## nhstt 0.8.0

- Renamed `get_key_measures_annual()` to
  [`get_measures_annual()`](https://bennettoxford.github.io/nhstt/reference/get_measures_annual.md)
- Renamed `get_activity_performance_monthly()` to
  [`get_measures_monthly()`](https://bennettoxford.github.io/nhstt/reference/get_measures_monthly.md)
- Renamed
  [`get_therapy_position_annual()`](https://bennettoxford.github.io/nhstt/reference/get_therapy_position_annual.md)
  to `get_therapy_annual()`
- Added
  [`available_versions()`](https://bennettoxford.github.io/nhstt/reference/available_versions.md)
  and the option to load a specific data version

## nhstt 0.7.1

- Fixed errors in
  [`get_proms_annual()`](https://bennettoxford.github.io/nhstt/reference/get_proms_annual.md)
  and added the `measure_time` column

## nhstt 0.7.0

- Added functions to create, summarise, explore, and plot monthly
  measures
- Added monthly data back to January 2021

## nhstt 0.6.0

- Data is now downloaded as pre-built files from GitHub Releases
- Added monthly data for October 2025 to March 2026
- Added 2019-20 to 2021-22 to the annual PROMs and therapy position data

## nhstt 0.5.0

- Added
  [`get_proms_annual()`](https://bennettoxford.github.io/nhstt/reference/get_proms_annual.md)
  for patient-reported outcome measures (PROMs)
- Added
  [`get_therapy_position_annual()`](https://bennettoxford.github.io/nhstt/reference/get_therapy_position_annual.md)
- Added
  [`summarise_percentiles()`](https://bennettoxford.github.io/nhstt/reference/summarise_percentiles.md)

## nhstt 0.3.0

- Added
  [`get_metadata_providers()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_providers.md)
- Renamed `clear_cache()` to
  [`cache_clear()`](https://bennettoxford.github.io/nhstt/reference/cache_clear.md)

## nhstt 0.2.2

- Improved the metadata pages

## nhstt 0.2.1

- Fixed the website build
- Updated the monthly how-to guide

## nhstt 0.2.0

- Added
  [`get_metadata_monthly()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_monthly.md),
  [`get_metadata_measures_annual()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_measures_annual.md),
  and
  [`get_metadata_variables_annual()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_variables_annual.md)
- Added how-to guides for annual and monthly data

## nhstt 0.1.0

- Added `get_key_measures_annual()` and
  `get_activity_performance_monthly()`, which replace the first set of
  functions
- Added
  [`available_nhstt_reports()`](https://bennettoxford.github.io/nhstt/reference/available_nhstt_reports.md),
  [`cache_info()`](https://bennettoxford.github.io/nhstt/reference/cache_info.md),
  and `clear_cache()`

## nhstt 0.0.1

- First version of the package
