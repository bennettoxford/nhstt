# Notes for developers

## Requirements

- R (\>= 4.0), [just](https://github.com/casey/just),
  [air](https://github.com/posit-dev/air/), [Quarto
  CLI](https://quarto.org/docs/get-started/),
  [gh](https://cli.github.com/)

Run `just list` to see all available recipes.

## Data pipeline

Users call `get_*()`, which reads the current version and URL from
`tidy_data_sources.yml`. It downloads the pre-built parquet and caches
it at `~/.cache/R/nhstt/tidy/{dataset}.parquet`. Later calls read the
cached file.

Developers run `build_tidy_data(dataset)`, or `just build-data` for all
datasets. This downloads the raw source files, applies the tidy pipeline
to every period, and writes a combined parquet to `data-raw/`. We
publish the parquets as GitHub Release assets, so you can also use them
from Python, Julia, or any language that reads parquet.

### Available datasets

| Function | Frequency | First period | Last period | Periods | Version |
|:---|:---|:---|:---|---:|---:|
| [`get_measures_annual()`](https://bennettoxford.github.io/nhstt/reference/get_measures_annual.md) | annual | 2012-13 | 2025-26 | 14 | 0.5.0 |
| [`get_proms_annual()`](https://bennettoxford.github.io/nhstt/reference/get_proms_annual.md) | annual | 2019-20 | 2025-26 | 7 | 0.3.0 |
| [`get_therapy_position_annual()`](https://bennettoxford.github.io/nhstt/reference/get_therapy_position_annual.md) | annual | 2019-20 | 2025-26 | 7 | 0.2.0 |
| [`get_measures_monthly()`](https://bennettoxford.github.io/nhstt/reference/get_measures_monthly.md) | monthly | 2021-01 | 2026-10 | 70 | 0.7.0 |
| [`get_measures_quarterly()`](https://bennettoxford.github.io/nhstt/reference/get_measures_quarterly.md) | quarterly | 2022-23-q2 | 2026-27-q2 | 17 | 0.3.0 |
| [`get_metadata_measures_annual()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_measures_annual.md) | annual | 2024-25 | 2025-26 | 2 | 0.2.0 |
| [`get_metadata_variables_annual()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_variables_annual.md) | annual | 2024-25 | 2025-26 | 2 | 0.2.0 |
| [`get_metadata_monthly()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_monthly.md) | monthly | 2026-07 | 2026-07 | 1 | 0.2.0 |
| [`get_metadata_providers()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_providers.md) | live | current | current | 1 | 0.3.0 |

### Approximate build times

We timed one period per dataset and multiplied it by the number of
periods. The numbers are hardcoded and were last measured on 2026-07-13.
They are not measured again on render because timing a build of every
dataset takes ages. To update them, run the `build-times` chunk in
`DEVELOPERS.Rmd` interactively (it has `eval = FALSE`) and paste the
table it prints over the one below.

| Dataset | Timed period | Periods | Time for one (s) | Est. full build (min) |
|:---|:---|---:|---:|---:|
| `measures_annual` | 2024-25 | 8 | 62.0 | 8.3 |
| `proms_annual` | 2024-25 | 6 | 212.2 | 21.2 |
| `therapy_position_annual` | 2024-25 | 6 | 0.6 | 0.1 |
| `measures_monthly` | 2026-05 | 65 | 6.0 | 6.6 |

## Annual measures before 2017-18

The annual reports from 2012-13 to 2016-17 use a different format from
later years. Up to 2014-15 they are XLSX workbooks. 2015-16 and 2016-17
are ZIP packs of CSVs. The layout changes every year. For these years
`measures_annual` has England totals only. It has no breakdowns and no
organisations below England.

The `measures_annual` entry in `raw_annual_data_config.yml` has
`legacy_archive: "annual_legacy"`. This tells
[`build_tidy_data()`](https://bennettoxford.github.io/nhstt/reference/build_tidy_data.md)
to add these rows with
[`tidy_annual_legacy_totals()`](https://bennettoxford.github.io/nhstt/reference/tidy_annual_legacy_totals.md)
in `R/raw-annual-legacy.R`. It also adds these years to
[`available_nhstt_reports()`](https://bennettoxford.github.io/nhstt/reference/available_nhstt_reports.md).
The `annual_legacy` archive says where each measure is in each year’s
file. The rows then go through the same tidy config as later years.

The build stops if a published percentage does not match its count. This
catches a column read from the wrong position. Measures without a
percentage have no such check, and neither does any of 2012-13. We
checked their column positions by hand against the source headers.

Some measures are missing in early years.

- 2013-14 and 2012-13 do not publish the number not at caseness.
- 2012-13 was the first year of the dataset, so only referrals received
  in that year count. Its outcomes are grouped differently. We include
  only the recovery and reliable recovery counts, with no percentages.

## Publishing new data

Each dataset has its own releases. Updating the monthly data does not
affect the versions or caches of the annual datasets.

1.  Update raw config (e.g. `raw_monthly_data_config.yml`) with new
    sources

2.  Add the new version (`version` + `url`) at the top of the dataset’s
    `versions` list in `inst/config/tidy_data_sources.yml`. The first
    entry is the default. Copy the `url` from the previous entry and
    update the version. `just release` creates the tag
    `{dataset-with-dashes}-v{version}`, so the URL is
    `https://github.com/bennettoxford/nhstt/releases/download/{tag}/{dataset}.parquet`

3.  Run `just build-data` to rebuild all parquets in `data-raw/`

4.  Push the branch, then create a GitHub Release with `just release`.
    It tags the current branch, so you can run it from a pull request
    branch before merging:

    ``` bash
    just release measures_monthly 0.5.0 "Monthly activity and performance data YYYY-MM to YYYY-MM"
    ```

5.  Check the `url` in `tidy_data_sources.yml` matches the parquet asset
    URL on the release page. If not, copy it from there

6.  Run `just docs` to check the vignettes with the released data. The
    pkgdown check on the pull request downloads the same release

NHS Digital replaces the monthly metadata file
(`metadata_measures_monthly`) every month. They upload an xlsx with a
new date and delete the old one, so the URL in `raw_metadata_config.yml`
breaks each time. When the build fails to download it, find the current
link on the [NHS Talking Therapies data set reports
page](https://digital.nhs.uk/data-and-information/data-collections-and-data-sets/data-sets/improving-access-to-psychological-therapies-data-set/improving-access-to-psychological-therapies-data-set-reports).
Then make these updates.

- Change the period, URL, and cell range in `raw_metadata_config.yml`
- Recreate the raw fixture with
  [`create_raw_fixture()`](https://bennettoxford.github.io/nhstt/reference/create_raw_fixture.md)
- Change the period in the tests
- Change the source link in the
  [`get_metadata_monthly()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_monthly.md)
  docs

We publish provider metadata the same way, see [Provider
metadata](#provider-metadata).

## Provider metadata

[`get_metadata_providers()`](https://bennettoxford.github.io/nhstt/reference/get_metadata_providers.md)
downloads a published parquet like every other getter.
`build_tidy_data("metadata_providers")` builds that parquet with
[`build_metadata_providers()`](https://bennettoxford.github.io/nhstt/reference/build_metadata_providers.md)
in four steps.

1.  Take the provider codes from the published annual measures
2.  Look up each provider in the live NHS Organisation Data Service
    (ODS) API with
    [`get_ods_data()`](https://bennettoxford.github.io/nhstt/reference/get_ods_data.md)
3.  Add latitude and longitude for each postcode from
    [postcodes.io](https://postcodes.io/) with
    [`get_postcode_coordinates()`](https://bennettoxford.github.io/nhstt/reference/get_postcode_coordinates.md)
4.  Add the last period each provider reported, and the latest period,
    in the published annual, quarterly, and monthly data with
    [`add_provider_reporting()`](https://bennettoxford.github.io/nhstt/reference/add_provider_reporting.md)

Steps 1 and 4 read the published datasets. Rebuild provider metadata
after releasing new annual, quarterly, or monthly data, so the reporting
columns include the new period. ODS changes over time, so the
`retrieved_date` column records the day of the build.

``` bash
just build-data-metadata
just release metadata_providers 0.2.0 "Provider organisation metadata from ODS"
```

### Providers vignette

`vignettes/providers.qmd` draws the providers map and table. Three files
sit in `vignettes/assets/`.

- `providers.js` has the map interactions, passed to
  [`htmlwidgets::onRender()`](https://rdrr.io/pkg/htmlwidgets/man/onRender.html)
- `providers.css` has the page styles
- `nhs-england-regions.geojson` has the NHS England region boundaries

The vignette reads the JavaScript and CSS into the page when it renders,
so the pkgdown site needs no extra files.

The region boundaries come from the [Office for National Statistics
(ONS) Open Geography Portal](https://geoportal.statistics.gov.uk/).
[`update_region_boundaries()`](https://bennettoxford.github.io/nhstt/reference/update_region_boundaries.md)
downloads them and renames the fields to `region_code` and
`region_name`, so the vignette does not depend on the boundary year. To
update them, change the default `url` and the year in `attribution`,
then run `just update-region-boundaries`. The region names must match
the `region_name` values from ODS. If they do not, clicking a region on
the map hides every provider.

## Configuration files

All in `inst/config/`:

- `tidy_data_sources.yml` has the version and GitHub Release URL per
  released dataset
- `raw_*_config.yml` has the raw source archives, URLs, and periods
- `tidy_*_config.yml` has the tidy transformations (filters,
  derivations, columns)

After changing raw config column structure, run `just update-schemas` to
update `inst/schemas/`.

## Dev utilities

Internal functions in `R/dev-utils.R` (load with
`devtools::load_all()`):

- [`list_archives_periods()`](https://bennettoxford.github.io/nhstt/reference/list_archives_periods.md)
  lists all archives and available periods
- `list_archive_files("annual_main", "2024-25")` lists the CSV files
  inside an archive
- `read_archive_file("annual_main", "2024-25", "main")` reads a specific
  file
- `compare_schemas("main")` shows column changes across periods
- `build_tidy_data("dataset_name")` builds the combined parquet for one
  dataset
- [`update_region_boundaries()`](https://bennettoxford.github.io/nhstt/reference/update_region_boundaries.md)
  downloads the region boundaries for the providers map

## Resources

- [R Packages (2e)](https://r-pkgs.org/)
- [Advanced R](https://adv-r.hadley.nz/)
