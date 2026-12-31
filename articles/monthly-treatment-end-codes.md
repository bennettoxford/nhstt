# Analyse treatment end codes

This guide shows how to analyse treatment end codes in the monthly data,
and how to compare services. It has the R code for our blog post [From
public NHS Talking Therapies reports to research
insights](https://talkingtherapies.opensafely.org/from-public-nhs-talking-therapies-reports-to-research-insights-introducing-the-nhstt-r-package/).
See [Monthly
data](https://bennettoxford.github.io/nhstt/articles/monthly-data.md)
for a description of the dataset, and [Monthly core
measures](https://bennettoxford.github.io/nhstt/articles/monthly-measures-core.md)
for all measures.

Public NHS Talking Therapies (NHS TT) data has been used to study
variation between services ([Clark et al. 2018](#ref-Clark2018a); [Clark
2018](#ref-Clark2018b)). The examples here show what you can do with the
data. They are not meant to draw conclusions about individual services.

## Load the data

``` r

library(nhstt)
library(ggplot2)
library(dplyr)
library(gt)
```

``` r

df_measures_monthly <- get_measures_monthly()
START_DATE_NHSTT <- min(df_measures_monthly$start_date)
END_DATE_NHSTT <- max(df_measures_monthly$end_date)

df_monthly_metadata <- get_metadata_monthly()
```

``` r

# Five end codes for referrals seen and taken on for a course of treatment
referral_ended_measures <- c(
  "M066",
  "M344",
  "M341",
  "M070",
  "M069"
)

# Measures table pairing each end code with the denominator M076, which
# counts referrals that finished a course of treatment (at least two
# clinical sessions before discharge)
df_measures <- df_measures_monthly |>
  create_measures(
    numerators = referral_ended_measures,
    denominator = "M076"
  )

# Four most commonly recorded end codes used in the figures
selected_measures <- c(
  "M066",
  "M070",
  "M341",
  "M344"
)
```

``` r

# Provider codes of the two services to highlight in the decile charts
selected_services <- c("CODE_A", "CODE_B")
```

``` r

# Keep unfiltered data available for exploration
df_measures_all <- df_measures

# Overview of all services (one row per service with reporting periods,
# denominator counts, and median ratios), useful for getting a feel for the
# data before choosing thresholds; explore_services() builds on this summary
df_services_summary <- summarise_measures(df_measures_all)

# Thresholds used for service exclusions
MEDIAN_THRESHOLD <- 20
RATIO_THRESHOLD <- .99

# Explore services crossing the chosen thresholds
df_explored_services <- explore_services(
  df_measures_all,
  median_threshold = MEDIAN_THRESHOLD,
  ratio_threshold = RATIO_THRESHOLD
)

# After reviewing the explored services, exclude them and treat
# proportions above 100% as missing
df_measures <- df_measures_all |>
  filter(!org_code2 %in% df_explored_services$org_code2) |>
  mutate(ratio = if_else(ratio > 1, NA_real_, ratio))

# Counts reported in the text
N_SERVICES_EXCLUDED <- n_distinct(df_explored_services$org_code2)
N_DATA_POINTS_EXCLUDED <- df_measures_all |>
  filter(!org_code2 %in% df_explored_services$org_code2, ratio > 1) |>
  nrow()
```

## Treatment end codes

When a referral ends, services record the reason with a treatment end
code. There are three groups of codes: (1) referred but not seen, (2)
seen but not taken on for a course of treatment, and (3) seen and taken
on for a course of treatment. A course of treatment means at least two
clinical sessions (coded as ‘assessment and treatment’ or ‘treatment’)
before discharge ([National Collaborating Centre for Mental Health
2024](#ref-NationalCollaboratingCentreForMentalHealth2024)).

In this example, we look at the third group.
[Table 1](#tbl-monthly-end-code-measures) shows the five end codes and
`M076`, the number of referrals that finished a course of treatment,
which we use as the denominator. The figures show the four most common
codes. Deceased (`M069`) is recorded in too few referrals to visualise.

Show table code

``` r

# Summary counts for numerator end codes
df_numerator_summary <- df_measures |>
  group_by(measure_id) |>
  summarise(
    total_events = sum(numerator, na.rm = TRUE),
    n_services = n_distinct(org_code2[!is.na(numerator)])
  )

# Summary counts for denominator (M076)
df_denominator_summary <- df_measures_monthly |>
  filter(measure_id == "M076", group_type == "Provider") |>
  group_by(measure_id) |>
  summarise(
    total_events = sum(value, na.rm = TRUE),
    n_services = n_distinct(org_code2[!is.na(value)])
  )

df_measure_summary <- bind_rows(df_numerator_summary, df_denominator_summary) |>
  mutate(
    group_label = if_else(
      measure_id == "M076",
      "Denominator: Referrals that finished a course of treatment",
      "Numerator: Treatment end codes (seen and taken on for a course of treatment)"
    )
  ) |>
  arrange(
    factor(
      group_label,
      levels = c(
        "Numerator: Treatment end codes (seen and taken on for a course of treatment)",
        "Denominator: Referrals that finished a course of treatment"
      )
    ),
    desc(total_events)
  )

df_monthly_metadata |>
  filter(measure_id %in% c(referral_ended_measures, "M076")) |>
  select(measure_id, description) |>
  left_join(df_measure_summary, by = "measure_id") |>
  gt(groupname_col = "group_label") |>
  row_group_order(
    groups = c(
      "Numerator: Treatment end codes (seen and taken on for a course of treatment)",
      "Denominator: Referrals that finished a course of treatment"
    )
  ) |>
  tab_style(
    style = list(cell_text(align = "left", v_align = "top", weight = "bold")),
    locations = cells_body(columns = measure_id)
  ) |>
  tab_style(
    style = list(cell_text(align = "left", v_align = "top")),
    locations = cells_body(columns = description)
  ) |>
  fmt_number(columns = total_events, decimals = 0) |>
  cols_label(
    measure_id = "ID",
    description = "Description",
    total_events = "Total events",
    n_services = "NHS TT services"
  )
```

| ID | Description | Total events | NHS TT services |
|----|----|----|----|
| Numerator: Treatment end codes (seen and taken on for a course of treatment) |  |  |  |
| M066 | Count of referrals with an end date in the reporting period - Improving Access to Psychological Therapies care spell end code is 'Mutually agreed completion of treatment’ | 2,084,960 | 121 |
| M069 | Count of referrals that ended in the reporting period with an end code of ‘Deceased (Seen and taken on for a course of treatment)’ | 340 | 10 |
| M070 | Count of referrals that ended in the reporting period with an end code of ‘Not Known (Seen and taken on for a course of treatment)’ | 71,090 | 61 |
| M341 | Count of referrals that ended in the reporting period with an end code of ‘Termination of treatment earlier than patient requested’ | 96,475 | 72 |
| M344 | Count of referrals that ended in the reporting period with an end code of ‘Termination of treatment earlier than Care Professional planned’ | 1,186,310 | 116 |
| Denominator: Referrals that finished a course of treatment |  |  |  |
| M076 | Count of referrals with a discharge date in the period that had at least two treatment sessions (excluding follow up) | 3,897,025 | 185 |

Table 1: Treatment end codes for referrals seen and taken on for a
course of treatment, with total recorded events and number of services.
M076 is the denominator.

## Monthly trends and variation in treatment end codes

Services differ a lot in size, so we show counts and proportions of all
referrals that finished a course of treatment (`M076`).

We made two decisions about data quality:

- We excluded 401 data points with a proportion above 100%, as these are
  not plausible.
- We excluded 64 services with a median monthly `M076` count below 20,
  or with an end code proportion of 99% or more in at least one
  reporting period, as these are difficult to interpret.

This is an example and not a recommended approach. Your decisions should
depend on your research question. If a pattern looks unusual, compare
the monthly data with the annual report, see [Differences across
reporting
periods](https://bennettoxford.github.io/nhstt/articles/reporting-period-differences.md).

### Trends across all services

[Figure 1](#fig-monthly-end-code-measures-counts) shows the monthly
count of each end code, with one line for each service.

``` r

df_measures |>
  filter(measure_id %in% selected_measures) |>
  plot_measures(y = "numerator", panel_tags = TRUE) +
  labs(y = "Count of treatment end codes")
```

![Line charts of monthly counts, with one panel for each of four
treatment end codes and one line for each
service.](monthly-treatment-end-codes_files/figure-html/fig-monthly-end-code-measures-counts-1.png)

Figure 1: Monthly trends of individual NHS TT services in counts of
treatment end codes for referrals seen and taken on for a course of
treatment, for the four most commonly recorded end codes.

[Figure 2](#fig-monthly-end-code-measures-proportions) shows the same
end codes as proportions. Most services fall within a similar range and
follow consistent trends. A few services are consistent outliers,
particularly for *Completed* (`M066`), *Before care professional
planned* (`M344`), and *Unknown treated* (`M070`).

``` r

df_measures |>
  filter(measure_id %in% selected_measures) |>
  plot_measures(y = "ratio", panel_tags = TRUE) +
  labs(y = "Proportion of referrals finishing a course of treatment")
```

![Line charts of monthly proportions, with one panel for each of four
treatment end codes and one line for each
service.](monthly-treatment-end-codes_files/figure-html/fig-monthly-end-code-measures-proportions-1.png)

Figure 2: Monthly trends of individual NHS TT services in the proportion
of finished-course referrals (M076) assigned each treatment end code for
referrals seen and taken on for a course of treatment, for the four most
commonly recorded end codes.

### Compare services with decile bands

[Figure 3](#fig-monthly-end-code-measures-deciles) shows two example
services and the distribution across all services. The bands go from the
10th to the 90th percentile, so a service outside the bands is in the
top or bottom 10% for that month. Wider bands mean more variation
between services. Read more on [why we use decile
charts](https://www.bennett.ox.ac.uk/blog/2019/04/communicating-variation-in-prescribing-why-we-use-deciles/).
The charts are not rankings of service quality.

``` r

df_measures |>
  filter(measure_id %in% selected_measures) |>
  plot_measures_deciles(
    highlight_services = selected_services,
    hide_service_names = TRUE,
    panel_tags = TRUE
  ) +
  labs(y = "Proportion of referrals finishing a course of treatment")
```

![Decile charts of monthly proportions, with one panel for each of four
treatment end codes and lines for two example
services.](monthly-treatment-end-codes_files/figure-html/fig-monthly-end-code-measures-deciles-1.png)

Figure 3: Decile charts showing overall variation and two example
services for treatment end codes among referrals seen and taken on for a
course of treatment, expressed as proportions of finished-course
referrals (M076), for the four most commonly recorded end codes. Shaded
bands show the 10th to 90th percentile range in decile steps. The dark
line shows the median.

For *Completed* (panel A), *Service A* is below the median in 99% of
months and *Service B* in 14%. For *Before care professional planned*
(panel D), *Service B* is one of the lowest services until 2024 and
moves above the median during 2025. *Service B* only has data for some
months in panels B and C.

## Next steps

Read the NHS England [data quality
notes](https://digital.nhs.uk/binaries/content/assets/website-assets/data-and-information/datasets/nhs-talking-therapies/nhs_talking_therapies_dq_note-260327.xlsx)
before you use this data. If you have questions or ideas, [open an issue
on GitHub](https://github.com/bennettoxford/nhstt/issues).

## References

Clark, David M. 2018. “Realising the Mass Public Benefit of
Evidence-Based Psychological Therapies: The IAPT Program.” *Annual
Review of Clinical Psychology*, ahead of print, January 19.
<https://doi.org/10.1146/annurev-clinpsy-050817-084833>.

Clark, David M, Lauren Canvin, John Green, Richard Layard, Stephen
Pilling, and Magdalena Janecka. 2018. “Transparency about the Outcomes
of Mental Health Services (IAPT Approach): An Analysis of Public Data.”
*The Lancet* 391 (10121): 679–86.
<https://doi.org/10.1016/S0140-6736(17)32133-5>.

National Collaborating Centre for Mental Health. 2024. *NHS Talking
Therapies for Anxiety and Depression Manual*.
<https://www.england.nhs.uk/publication/the-improving-access-to-psychological-therapies-manual/>.
