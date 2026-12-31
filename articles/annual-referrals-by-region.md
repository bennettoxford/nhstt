# Compare referrals and finished treatments by region

> **Note:** This guide is an example of how to use the data and may
> contain errors. We have not validated the results.

This guide shows how to compare depression referrals and finished
treatments by region with the annual data. See [Annual
data](https://bennettoxford.github.io/nhstt/articles/annual-data.md) for
a description of the dataset, and [Annual
measures](https://bennettoxford.github.io/nhstt/articles/annual-measures.md)
for the measures and breakdowns.

## Load the data

``` r

# Load packages
library(nhstt)
library(ggplot2)
library(dplyr)
library(scales)
library(stringr)
library(patchwork)

# Measures to analyse, with labels for the figure
selected_measure_labels <- c(
  referrals_received = "Referrals received",
  finished_course_treatment = "Finished course of treatment"
)

# Filters for data selection
selected_org_type <- "Commissioning Region"
excluded_org_name <- "UNKNOWN"
selected_measure_statistic <- "count"
# The variable type was renamed after 2019-20
selected_variable_type <- c("Problem Descriptor", "Presenting Complaint")
selected_variable_a <- "Depression"
selected_variable_b <- "NULL"

# Get measures_annual data
measures_annual <- get_measures_annual() |>
  filter(reporting_period >= "2019-20")
```

## Select the data

We select referrals received and finished courses of treatment for
depression in each region:

``` r

# Select data for analysis
selected_measures <- measures_annual |>
  filter(org_type == selected_org_type) |>
  filter(org_name != excluded_org_name) |>
  filter(measure_name %in% names(selected_measure_labels)) |>
  filter(measure_statistic == selected_measure_statistic) |>
  filter(variable_type %in% selected_variable_type) |>
  filter(variable_a == selected_variable_a) |>
  filter(variable_b == selected_variable_b) |>
  select(
    start_date,
    end_date,
    org_name,
    variable_type,
    variable_a,
    variable_b,
    measure_statistic,
    measure_name,
    value
  )

# Tidy data for analysis
selected_measures <- selected_measures |>
  mutate(
    org_name = str_to_title(str_remove(org_name, "\\s*COMMISSIONING REGION$")),
    org_name = str_replace_all(org_name, "\\b(Of|And)\\b", tolower),
    measure_name = factor(
      measure_name,
      levels = names(selected_measure_labels),
      labels = selected_measure_labels
    )
  )
```

## Create a figure

[Figure 1](#fig-referrals-region) shows the trends in each region,
arranged like a map of England.

Show figure code

``` r

# Arrange regions roughly as they sit on a map of England
region_order <- c(
  "North West",
  "North East and Yorkshire",
  "Midlands",
  "East of England",
  "South West",
  "South East",
  "London"
)

region_layout <- "
AB#
CD#
EFG
"

plot_data <- selected_measures |>
  mutate(value = as.numeric(value))

value_max <- max(plot_data$value, na.rm = TRUE)

fig_dep_ref_tx_by_region <- region_order |>
  lapply(\(region) {
    plot_data |>
      filter(org_name == region) |>
      ggplot(
        aes(
          y = value,
          x = end_date,
          colour = measure_name,
          shape = measure_name
        )
      ) +
      geom_line(alpha = 0.2) +
      geom_point(size = 2) +
      labs(
        title = region,
        x = "End date of yearly interval",
        y = NULL,
        colour = NULL,
        shape = NULL
      ) +
      scale_x_date(
        breaks = unique(plot_data$end_date),
        labels = label_date("%b\n%Y")
      ) +
      scale_y_continuous(
        labels = label_number(accuracy = 1),
        limits = c(0, value_max)
      ) +
      scale_colour_viridis_d(end = .6)
  }) |>
  wrap_plots(
    design = region_layout,
    guides = "collect",
    axis_titles = "collect"
  ) &
  theme(
    legend.position = "bottom",
    text = element_text(size = 14),
    plot.title = element_text(size = 12, face = "bold")
  )

fig_dep_ref_tx_by_region
```

![Line charts of referrals received and finished courses of treatment
for depression, with one panel for each
region.](annual-referrals-by-region_files/figure-html/fig-referrals-region-1.png)

Figure 1: Trends for counts of referrals received and finished course of
treatment for depression broken down by region.
