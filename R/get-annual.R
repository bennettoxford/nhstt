#' Get annual key performance measures
#'
#' Get annual key performance measures including referrals, assessments,
#' treatment completions, recovery rates, and waiting times by organisation
#'
#' Periods from 2012-13 to 2016-17 contain England totals only, with no
#' breakdowns. Some measures are not published for these years. 2012-13 was
#' the first year of the dataset and only counts referrals received in that
#' year, so it is not directly comparable with later years.
#'
#' @param periods Character vector, specifying periods (e.g., "2023-24", "2024-25").
#' If NULL (default), returns all available annual periods
#' @param use_cache Logical, specifying whether to use cached data if available. Default TRUE.
#' @param version Character, specifying a pinned data version (e.g., "0.1.0").
#' If NULL (default), the latest version is used. See [available_versions()].
#'
#' @return Tibble with key measures data in long format
#'
#' @source
#' NHS England.
#' [NHS Talking Therapies for Anxiety and Depression Annual Reports](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports)
#'
#' @export
#' @examples
#' \dontrun{
#' # Get all annual periods
#' measures_df <- get_measures_annual()
#'
#' # Get specific annual periods
#' measures_df <- get_measures_annual(periods = c("2023-24", "2024-25"))
#'
#' # Re-download to get the latest data version
#' measures_df <- get_measures_annual(use_cache = FALSE)
#'
#' # Pin to a specific data version for reproducibility
#' measures_df <- get_measures_annual(version = "0.1.0")
#' }
get_measures_annual <- function(
  periods = NULL,
  use_cache = TRUE,
  version = NULL
) {
  get_tidy_dataset("measures_annual", periods, use_cache, version)
}

#' Get annual patient-reported outcome measures (PROMs)
#'
#' Get the mean and standard deviation (SD) of annual patient-reported outcome
#' measures, broken down by therapy type, problem descriptor, and provider.
#'
#' @param periods Character vector, specifying periods (e.g., "2023-24", "2024-25").
#' If NULL (default), returns all available annual periods
#' @param use_cache Logical, specifying whether to use cached data if available. Default TRUE.
#' @param version Character, specifying a pinned data version (e.g., "0.1.0").
#' If NULL (default), the latest version is used. See [available_versions()].
#'
#' @return Tibble with key measures data in long format
#'
#' @source
#' NHS England.
#' [NHS Talking Therapies for Anxiety and Depression Annual Reports](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports)
#'
#' @export
#' @examples
#' \dontrun{
#' # Get all annual periods
#' proms_df <- get_proms_annual()
#'
#' # Get specific annual periods
#' proms_df <- get_proms_annual(periods = c("2023-24", "2024-25"))
#'
#' # Re-download to get the latest data version
#' proms_df <- get_proms_annual(use_cache = FALSE)
#'
#' # Pin to a specific data version for reproducibility
#' proms_df <- get_proms_annual(version = "0.1.0")
#' }
get_proms_annual <- function(
  periods = NULL,
  use_cache = TRUE,
  version = NULL
) {
  get_tidy_dataset("proms_annual", periods, use_cache, version)
}

#' Get position of therapy types within the referral pathways
#'
#' Get the number of courses of therapy by therapy type and position within the referral pathway.
#' A course of therapy is 2 or more attended treatment appointments in a referral pathway with the same therapy type recorded.
#' Counts are based on referrals finishing a course of treatment in the year.
#' Other low/high intensity and low/high employment support therapy types are excluded.
#'
#' @param periods Character vector, specifying periods (e.g., "2023-24", "2024-25").
#' If NULL (default), returns all available annual periods
#' @param use_cache Logical, specifying whether to use cached data if available. Default TRUE.
#' @param version Character, specifying a pinned data version (e.g., "0.1.0").
#' If NULL (default), the latest version is used. See [available_versions()].
#'
#' @return Tibble with key measures data in long format
#'
#' @source
#' NHS England.
#' [NHS Talking Therapies for Anxiety and Depression Annual Reports](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports)
#'
#' @export
#' @examples
#' \dontrun{
#' # Get all annual periods
#' therapy_df <- get_therapy_position_annual()
#'
#' # Get specific annual periods
#' therapy_df <- get_therapy_position_annual(periods = c("2023-24", "2024-25"))
#'
#' # Re-download to get the latest data version
#' therapy_df <- get_therapy_position_annual(use_cache = FALSE)
#'
#' # Pin to a specific data version for reproducibility
#' therapy_df <- get_therapy_position_annual(version = "0.1.0")
#' }
get_therapy_position_annual <- function(
  periods = NULL,
  use_cache = TRUE,
  version = NULL
) {
  get_tidy_dataset("therapy_position_annual", periods, use_cache, version)
}
