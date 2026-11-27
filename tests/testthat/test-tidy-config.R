test_that("load_tidy_config returns a list", {
  tidy_config <- load_tidy_config()

  expect_type(tidy_config, "list")
})

test_that("load_tidy_config has measures_annual dataset", {
  tidy_config <- load_tidy_config()

  expect_true("measures_annual" %in% names(tidy_config))
})

test_that("load_tidy_config has metadata dataset", {
  tidy_config <- load_tidy_config()

  expect_true("metadata_measures_monthly" %in% names(tidy_config))
})

test_that("measures_annual config contains expected sections", {
  tidy_config <- load_tidy_config()

  expect_true("filter" %in% names(tidy_config$measures_annual))
  expect_true("pivot_longer" %in% names(tidy_config$measures_annual))
})

test_that("metadata config contains expected sections", {
  tidy_config <- load_tidy_config()

  expect_true("rename" %in% names(tidy_config$metadata_measures_monthly))
  expect_true("select" %in% names(tidy_config$metadata_measures_monthly))
})

test_that("get_tidy_config returns configuration for dataset", {
  config <- get_tidy_config("measures_annual", "annual")

  expect_type(config, "list")
  expect_true("filter" %in% names(config))
  expect_true("pivot_longer" %in% names(config))
  expect_true("select" %in% names(config))
})

test_that("get_tidy_config returns configuration for metadata dataset", {
  config <- get_tidy_config("metadata_measures_monthly", "monthly")

  expect_type(config, "list")
  expect_true("select" %in% names(config))
})


test_that("validate_tidy_config accepts valid config", {
  tidy_config <- load_tidy_config()

  expect_invisible(validate_tidy_config(tidy_config))
})

test_that("validate_tidy_config errors with empty config", {
  invalid_config <- list()

  expect_error(
    validate_tidy_config(invalid_config),
    "must define at least one dataset"
  )
})

test_that("validate_tidy_config errors when pivot_longer missing measure_cols", {
  invalid_config <- list(
    test_dataset = list(
      pivot_longer = list(
        id_cols = c("org_code"),
        sep = "^(count)_(.+)$",
        names_to = c("stat", "name")
      )
    )
  )

  expect_error(
    validate_tidy_config(invalid_config),
    "missing measure_cols"
  )
})

test_that("validate_tidy_config errors when pivot_longer missing sep or names_to", {
  invalid_config <- list(
    test_dataset = list(
      pivot_longer = list(
        id_cols = c("org_code"),
        measure_cols = c("count_referrals")
      )
    )
  )

  expect_error(
    validate_tidy_config(invalid_config),
    "missing sep|missing names_to"
  )
})


test_that("separate_columns splits column into two parts", {
  df <- tibble::tibble(
    measure_name = c("count_referrals", "percentage_recovery", "mean_age"),
    value = c(100, 50.5, 35)
  )

  separate_config <- list(
    measure_name = list(
      into = c("measure_statistic", "measure_name"),
      sep = "^([^_]+)_(.+)$",
      remove = TRUE
    )
  )

  result <- separate_columns(df, separate_config)

  expect_named(
    result,
    c("value", "measure_statistic", "measure_name"),
    ignore.order = TRUE
  )
  expect_equal(result$measure_statistic, c("count", "percentage", "mean"))
  expect_equal(result$measure_name, c("referrals", "recovery", "age"))
})

test_that("separate_columns keeps original column when remove = FALSE", {
  df <- tibble::tibble(
    measure_name = c("count_referrals", "percentage_recovery")
  )

  separate_config <- list(
    measure_name = list(
      into = c("measure_statistic", "measure_name"),
      sep = "^([^_]+)_(.+)$",
      remove = FALSE
    )
  )

  result <- separate_columns(df, separate_config)

  expect_true("measure_source" %in% names(result))
  expect_equal(
    result$measure_source,
    c("count_referrals", "percentage_recovery")
  )
  expect_equal(result$measure_statistic, c("count", "percentage"))
  expect_equal(result$measure_name, c("referrals", "recovery"))
})

test_that("separate_columns handles values without separator", {
  df <- tibble::tibble(
    measure_name = c("count_referrals", "total")
  )

  separate_config <- list(
    measure_name = list(
      into = c("measure_statistic", "measure_name"),
      sep = "^([^_]+)_(.+)$",
      remove = TRUE
    )
  )

  result <- separate_columns(df, separate_config)

  expect_equal(result$measure_statistic, c("count", "total"))
  expect_equal(result$measure_name, c("referrals", "total"))
})


test_that("mutate_columns creates column with constant value", {
  df <- tibble::tibble(org_code = c("A", "B"), value = c(10, 20))

  mutate_config <- list(
    dataset_name = list(value = "measures_annual")
  )

  result <- mutate_columns(df, mutate_config)

  expect_true("dataset_name" %in% names(result))
  expect_equal(
    result$dataset_name,
    c("measures_annual", "measures_annual")
  )
})

test_that("mutate_columns formats date column", {
  df <- tibble::tibble(
    start_date = as.Date(c("2023-04-01", "2024-04-01")),
    value = c(10, 20)
  )

  mutate_config <- list(
    reporting_period = list(
      source_column = "start_date",
      "function" = "format",
      args = list(
        format = "%Y-%m"
      )
    )
  )

  result <- mutate_columns(df, mutate_config)

  expect_true("reporting_period" %in% names(result))
  expect_equal(result$reporting_period, c("2023-04", "2024-04"))
})

test_that("mutate_columns handles multiple mutations", {
  df <- tibble::tibble(
    start_date = as.Date("2023-04-01"),
    value = 10
  )

  mutate_config <- list(
    dataset_name = list(value = "test_dataset"),
    reporting_period = list(
      source_column = "start_date",
      "function" = "format",
      args = list(
        format = "%Y-%m"
      )
    )
  )

  result <- mutate_columns(df, mutate_config)

  expect_true(all(c("dataset_name", "reporting_period") %in% names(result)))
  expect_equal(result$dataset_name, "test_dataset")
  expect_equal(result$reporting_period, "2023-04")
})


test_that("tidy_dataset returns a tibble (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_s3_class(result, "tbl_df")
})

test_that("tidy_dataset has expected columns (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expected_cols <- expected_tidy_columns("measures_annual", "annual")

  expect_named(result, expected_cols, ignore.order = FALSE)
})

test_that("tidy_dataset has correct column order (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_equal(
    names(result)[1:3],
    c(
      "reporting_period",
      "start_date",
      "end_date"
    )
  )
})

test_that("tidy_dataset column types are correct (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_type(result$reporting_period, "character")
  expect_s3_class(result$start_date, "Date")
  expect_s3_class(result$end_date, "Date")
  expect_type(result$org_type, "character")
  expect_type(result$org_code, "character")
  expect_type(result$org_name, "character")
  expect_type(result$measure_statistic, "character")
  expect_type(result$measure_name, "character")

  expect_true(is.numeric(result$value) || is.character(result$value))
})

test_that("tidy_dataset has no missing required columns (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  required_cols <- c(
    "reporting_period",
    "start_date",
    "end_date",
    "measure_name",
    "measure_statistic",
    "value"
  )

  for (col in required_cols) {
    expect_true(
      !all(is.na(result[[col]])),
      info = paste0(col, " should not be all NA")
    )
  }
})

test_that("tidy_dataset snapshot test for column names (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_snapshot(names(result))
})

test_that("tidy_dataset converts value to numeric (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2025-26", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_type(result$value, "double")
  referrals <- result$value[
    result$variable_type == "Total" &
      result$measure_name == "referrals_received"
  ]
  expect_equal(referrals, 1813303)
})

test_that("tidy_dataset harmonises relabelled values (measures_annual)", {
  raw_list <- load_raw_data(
    "measures_annual",
    c("2017-18", "2022-23"),
    "annual"
  )
  raw_list[["2017-18"]]$VariableA[1] <- "Received only LI therapy"
  raw_list[["2017-18"]]$VariableB[1] <- "Mean Wait"
  raw_list[["2022-23"]]$VariableA[1] <- "First treatment"
  raw_list[["2022-23"]]$VariableB[1] <- "Generalized anxiety disorder"
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_true(all(
    c("Received only low intensity therapy", "Accessing services") %in%
      result$variable_a
  ))
  expect_true(all(
    c("Mean wait", "Generalised anxiety disorder") %in% result$variable_b
  ))
  expect_false(any(
    c("Received only LI therapy", "First treatment") %in% result$variable_a
  ))
})

test_that("tidy_dataset includes treatment contact counts (measures_annual)", {
  raw_list <- list(
    "2025-26" = tibble::tibble(
      OrgType = "England",
      OrgCode = "All",
      OrgName = "All",
      VariableType = "Total",
      VariableA = "NULL",
      VariableB = "NULL",
      Count_SecondTreatment = "680968",
      Count_EndedBeforeTreatment = "619989",
      Count_EndedAfterOneTreatment = "488831"
    )
  )

  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_equal(
    result$value[order(result$measure_name)],
    c(488831, 619989, 680968)
  )
  expect_equal(
    sort(result$measure_name),
    c("ended_after_one_treatment", "ended_before_treatment", "second_treatment")
  )
})

test_that("tidy_dataset harmonises waiting time measures (measures_annual)", {
  waiting_time_row <- function(...) {
    tibble::tibble(
      OrgType = "England",
      OrgCode = "All",
      OrgName = "All",
      VariableType = "Waiting Time",
      ...
    )
  }
  raw_list <- list(
    "2017-18" = waiting_time_row(
      VariableA = c("First treatment", "First to Second Treatment"),
      VariableB = c("<6 weeks", "Mean wait"),
      CountFirstTreatment = c("909143", "NULL"),
      MeanWaitEnteredTreatment = c("NULL", "37.9"),
      PercentageFinishedCourseTreatment = c("89.1", "NULL")
    ),
    "2024-25" = waiting_time_row(
      VariableA = c("Accessing services", "First to Second treatment"),
      VariableB = c("<6 weeks", "Mean wait"),
      Count_AccessingServices = c("1097827", "NULL"),
      Mean_WaitAccessingServices = c("NULL", "48.2"),
      Percentage_Variable_withFCT = c("91.6", "NULL")
    )
  )

  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expected <- tibble::tribble(
    ~reporting_period , ~variable_a                 , ~measure_statistic , ~measure_name               , ~value    ,
    "2017-18"         , "Accessing services"        , "count"            , "accessing_services"        ,  909143   ,
    "2017-18"         , "Accessing services"        , "percentage"       , "finished_course_treatment" ,      89.1 ,
    "2017-18"         , "First to Second treatment" , "mean"             , "wait_accessing_services"   ,      37.9 ,
    "2024-25"         , "Accessing services"        , "count"            , "accessing_services"        , 1097827   ,
    "2024-25"         , "Accessing services"        , "percentage"       , "finished_course_treatment" ,      91.6 ,
    "2024-25"         , "First to Second treatment" , "mean"             , "wait_accessing_services"   ,      48.2
  )
  actual <- result |>
    dplyr::select(names(expected)) |>
    dplyr::arrange(reporting_period, variable_a, measure_statistic)

  # "NULL" rows are dropped, so only published values remain
  expect_equal(actual, expected)
})

test_that("tidy_dataset converts to long format (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  raw_fixture <- load_raw_fixture("measures_annual", "2024-25", "annual")
  expect_gt(nrow(result), nrow(raw_fixture))
})

test_that("tidy_dataset handles multiple periods and schema variations (measures_annual)", {
  raw_list <- load_raw_data(
    "measures_annual",
    c("2017-18", "2024-25", "2025-26"),
    "annual"
  )
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_setequal(
    unique(result$reporting_period),
    c("2017-18", "2024-25", "2025-26")
  )

  n_rows_1718 <- nrow(load_raw_fixture(
    "measures_annual",
    "2017-18",
    "annual"
  ))
  n_rows_2425 <- nrow(load_raw_fixture(
    "measures_annual",
    "2024-25",
    "annual"
  ))
  expect_gt(nrow(result), n_rows_1718)
  expect_gt(nrow(result), n_rows_2425)

  expect_named(result, expected_tidy_columns("measures_annual", "annual"))
})

test_that("tidy_dataset cleans column names (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  expect_true(all(grepl("^[a-z][a-z0-9_]*$", names(result))))

  expect_false(any(grepl("\\s", names(result))))
  expect_false(any(grepl("[A-Z]", names(result))))
})

test_that("tidy_dataset applies org_type filter from config (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  config <- get_tidy_config("measures_annual", "annual")

  if (!is.null(config$filters$org_type)) {
    expect_true(all(result$org_type %in% config$filters$org_type))
  } else {
    expect_true("org_type" %in% names(result))
  }
})

test_that("tidy_dataset applies variable_type filter from config (measures_annual)", {
  raw_list <- load_raw_data("measures_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "measures_annual", "annual")

  config <- get_tidy_config("measures_annual", "annual")

  if (!is.null(config$filters$variable_type)) {
    expect_true(all(result$variable_type %in% config$filters$variable_type))
  } else {
    expect_true("variable_type" %in% names(result))
  }
})


test_that("tidy_dataset returns a tibble (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_s3_class(result, "tbl_df")
})

test_that("tidy_dataset has expected columns (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expected_cols <- expected_tidy_columns(
    "measures_monthly",
    "monthly"
  )

  expect_named(result, expected_cols, ignore.order = FALSE)
})

test_that("tidy_dataset has correct column order (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_equal(
    names(result)[1:3],
    c(
      "reporting_period",
      "start_date",
      "end_date"
    )
  )
})

test_that("tidy_dataset column types are correct (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_type(result$reporting_period, "character")
  expect_s3_class(result$start_date, "Date")
  expect_s3_class(result$end_date, "Date")
  expect_type(result$group_type, "character")
  expect_type(result$org_code1, "character")
  expect_type(result$org_name1, "character")
  expect_type(result$org_code2, "character")
  expect_type(result$org_name2, "character")
  expect_type(result$measure_id, "character")
  expect_type(result$measure_name, "character")
  expect_type(result$measure_statistic, "character")
})

test_that("tidy_dataset converts suppressed values to NA (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  suppressed_rows <- result[result$measure_id %in% c("M005", "ABC"), ]
  expect_true(all(is.na(suppressed_rows$value)))
})

test_that("tidy_dataset has no missing required columns (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  required_cols <- c(
    "reporting_period",
    "start_date",
    "end_date",
    "measure_name",
    "measure_statistic",
    "value"
  )

  for (col in required_cols) {
    expect_true(
      !all(is.na(result[[col]])),
      info = paste0(col, " should not be all NA")
    )
  }
})

test_that("tidy_dataset snapshot test for column names (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_snapshot(names(result))
})

test_that("tidy_dataset data remains in long format (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_true("measure_name" %in% names(result))
  expect_true("measure_statistic" %in% names(result))
  expect_gt(length(unique(result$measure_name)), 1)

  expect_true("value" %in% names(result))
  expect_false(any(grepl("^count_", names(result))))
})

test_that("tidy_dataset splits measure_statistic and measure_name (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  sample <- result[result$measure_id == "M001", ]
  expect_equal(unique(sample$measure_statistic), "count")
  expect_equal(unique(sample$measure_name), "referrals_received")
})

test_that("tidy_dataset handles multiple periods (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    c("2025-06", "2025-09"),
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_setequal(
    unique(result$reporting_period),
    c("2025-06", "2025-09")
  )

  expect_gt(sum(result$reporting_period == "2025-06"), 0)
  expect_gt(sum(result$reporting_period == "2025-09"), 0)

  config <- get_tidy_config("measures_monthly", "monthly")
  if (!is.null(config$filters$group_type)) {
    expect_true(all(result$group_type %in% config$filters$group_type))
  }
})

test_that("tidy_dataset cleans column names (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_true(all(grepl("^[a-z][a-z0-9_]*$", names(result))))

  expect_false(any(grepl("\\s", names(result))))
  expect_false(any(grepl("[A-Z]", names(result))))
})

test_that("tidy_dataset reporting_period in ISO format (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expected_periods <- format(result$start_date, "%Y-%m")
  expect_equal(result$reporting_period, expected_periods)

  expect_true(all(result$reporting_period == "2025-09"))
})

test_that("tidy_dataset parses dd/mm/YYYY dates (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2023-05",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  expect_equal(unique(result$start_date), as.Date("2023-05-01"))
  expect_equal(unique(result$end_date), as.Date("2023-05-31"))
  expect_true(all(result$reporting_period == "2023-05"))
})

test_that("tidy_dataset applies group_type filter from config (measures_monthly)", {
  raw_data <- load_raw_data(
    "measures_monthly",
    "2025-09",
    "monthly"
  )
  result <- tidy_dataset(raw_data, "measures_monthly", "monthly")

  config <- get_tidy_config("measures_monthly", "monthly")

  if (!is.null(config$filters$group_type)) {
    expect_true(all(result$group_type %in% config$filters$group_type))
  } else {
    expect_true("group_type" %in% names(result))
  }
})


test_that("tidy_dataset returns a tibble (metadata)", {
  raw_data <- load_raw_data("metadata_measures_monthly", "2026-07", "monthly")
  result <- tidy_dataset(raw_data, "metadata_measures_monthly", "monthly")

  expect_s3_class(result, "tbl_df")
})

test_that("tidy_dataset has expected columns (metadata)", {
  raw_data <- load_raw_data("metadata_measures_monthly", "2026-07", "monthly")
  result <- tidy_dataset(raw_data, "metadata_measures_monthly", "monthly")

  expected_cols <- expected_tidy_columns("metadata_measures_monthly", "monthly")
  expect_named(result, expected_cols, ignore.order = FALSE)
})

test_that("tidy_dataset sets reporting period for metadata", {
  raw_data <- load_raw_data("metadata_measures_monthly", "2026-07", "monthly")
  result <- tidy_dataset(raw_data, "metadata_measures_monthly", "monthly")

  expect_setequal(unique(result$reporting_period), "2026-07")
})

test_that("tidy_dataset keeps descriptive fields for metadata", {
  raw_data <- load_raw_data("metadata_measures_monthly", "2026-07", "monthly")
  result <- tidy_dataset(raw_data, "metadata_measures_monthly", "monthly")

  expect_true(all(nchar(result$description) > 0))
  expect_true(all(nchar(result$construction) > 0))
  expect_true(all(
    result$measure_id %in% c("M001", "M002", "M003", "M004", "M005")
  ))
})


test_that("tidy_dataset returns tibble for metadata measures main", {
  raw_data <- load_raw_data(
    "metadata_measures_main_annual",
    "2024-25",
    "annual"
  )
  result <- tidy_dataset(raw_data, "metadata_measures_main_annual", "annual")

  expect_s3_class(result, "tbl_df")
  expect_named(
    result,
    expected_tidy_columns("metadata_measures_main_annual", "annual")
  )
  expect_true(all(result$dataset_name == "measures_annual"))
})

test_that("tidy_dataset returns tibble for metadata measures additional", {
  raw_data <- load_raw_data(
    "metadata_measures_additional_annual",
    "2024-25",
    "annual"
  )
  result <- tidy_dataset(
    raw_data,
    "metadata_measures_additional_annual",
    "annual"
  )

  expect_s3_class(result, "tbl_df")
  expect_named(
    result,
    expected_tidy_columns("metadata_measures_additional_annual", "annual")
  )
  expect_true(any(grepl("therapy", result$dataset_name)))
})

test_that("tidy_dataset returns tibble for metadata variables main", {
  raw_data <- load_raw_data(
    "metadata_variables_main_annual",
    "2024-25",
    "annual"
  )
  result <- tidy_dataset(raw_data, "metadata_variables_main_annual", "annual")

  expect_s3_class(result, "tbl_df")
  expect_named(
    result,
    expected_tidy_columns("metadata_variables_main_annual", "annual")
  )
  expect_true(all(result$dataset_name == "measures_annual"))
})

test_that("tidy_dataset returns tibble for metadata variables additional", {
  raw_data <- load_raw_data(
    "metadata_variables_additional_annual",
    "2024-25",
    "annual"
  )
  result <- tidy_dataset(
    raw_data,
    "metadata_variables_additional_annual",
    "annual"
  )

  expect_s3_class(result, "tbl_df")
  expect_named(
    result,
    expected_tidy_columns("metadata_variables_additional_annual", "annual")
  )
  expect_true(any(grepl("therapy", result$dataset_name)))
})


test_that("tidy_dataset returns a tibble (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_s3_class(result, "tbl_df")
})

test_that("tidy_dataset has expected columns (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expected_cols <- expected_tidy_columns("proms_annual", "annual")

  expect_named(result, expected_cols, ignore.order = FALSE)
})

test_that("tidy_dataset has correct column order (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_equal(
    names(result)[1:3],
    c(
      "reporting_period",
      "start_date",
      "end_date"
    )
  )
})

test_that("tidy_dataset column types are correct (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_type(result$reporting_period, "character")
  expect_s3_class(result$start_date, "Date")
  expect_s3_class(result$end_date, "Date")
  expect_type(result$org_type, "character")
  expect_type(result$org_code, "character")
  expect_type(result$org_name, "character")
  expect_type(result$variable_type, "character")
  expect_type(result$variable_a, "character")
  expect_type(result$variable_b, "character")
  expect_type(result$measure_statistic, "character")
  expect_type(result$measure_name, "character")

  expect_true(is.numeric(result$value))
})

test_that("tidy_dataset sets variable_type to PROMs (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_true(all(result$variable_type == "PROMs"))
})

test_that("tidy_dataset renames variable_a to diagnosis (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  # Check that variable_a contains diagnosis values
  expect_true("variable_a" %in% names(result))
  expect_true(any(!is.na(result$variable_a)))
})

test_that("tidy_dataset renames variable_b to therapy_type (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  # Check that variable_b contains therapy type values
  expect_true("variable_b" %in% names(result))
  expect_true(any(!is.na(result$variable_b)))
})

test_that("tidy_dataset converts suppressed values to NA (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  # Check that suppression markers (*,-,NULL) are converted to NA
  # Row 5 in fixture has these markers
  expect_true(any(is.na(result$value)))

  # Verify numeric values are preserved
  expect_true(is.numeric(result$value))
})

test_that("tidy_dataset extracts correct measure statistics (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  # Check that measure statistics are correctly extracted
  expected_stats <- c("count", "mean", "sd", "percentage", "effect_size")
  expect_true(all(result$measure_statistic %in% expected_stats))
})

test_that("tidy_dataset extracts measure_time for PHQ/GAD/WSAS measures (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  proms_measures <- result |>
    dplyr::filter(measure_name %in% c("phq", "gad", "wsas"))

  # mean/sd have a start or end measure_time, effect_size does not
  mean_sd <- proms_measures |>
    dplyr::filter(measure_statistic %in% c("mean", "sd"))
  expect_true(all(mean_sd$measure_time %in% c("start", "end")))

  effect_size <- proms_measures |>
    dplyr::filter(measure_statistic == "effect_size")
  expect_true(all(is.na(effect_size$measure_time)))

  # measures without a start/end qualifier have NA measure_time
  other_measures <- result |>
    dplyr::filter(!measure_name %in% c("phq", "gad", "wsas"))
  expect_true(all(is.na(other_measures$measure_time)))
})

test_that("tidy_dataset has no missing required columns (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  required_cols <- c(
    "reporting_period",
    "start_date",
    "end_date",
    "measure_name",
    "measure_statistic",
    "value"
  )

  for (col in required_cols) {
    expect_true(
      !all(is.na(result[[col]])),
      info = paste0(col, " should not be all NA")
    )
  }
})

test_that("tidy_dataset snapshot test for column names (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_snapshot(names(result))
})

test_that("tidy_dataset converts to long format (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  raw_fixture <- load_raw_fixture("proms_annual", "2024-25", "annual")
  expect_gt(nrow(result), nrow(raw_fixture))
})

test_that("tidy_dataset harmonises relabelled values (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2020-21", "annual")
  raw_list[["2020-21"]]$Diagnosis[1] <- "Body Dysmorphic disorder"
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_true("Body Dysmorphic Disorder" %in% result$variable_a)
  expect_false("Body Dysmorphic disorder" %in% result$variable_a)
})

test_that("tidy_dataset cleans column names (proms_annual)", {
  raw_list <- load_raw_data("proms_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_true(all(grepl("^[a-z][a-z0-9_]*$", names(result))))

  expect_false(any(grepl("\\s", names(result))))
  expect_false(any(grepl("[A-Z]", names(result))))
})

test_that("tidy_dataset handles multiple periods and schema variations (proms_annual)", {
  raw_list <- load_raw_data(
    "proms_annual",
    c(
      "2019-20",
      "2020-21",
      "2021-22",
      "2022-23",
      "2023-24",
      "2024-25",
      "2025-26"
    ),
    "annual"
  )
  result <- tidy_dataset(raw_list, "proms_annual", "annual")

  expect_setequal(
    unique(result$reporting_period),
    c(
      "2019-20",
      "2020-21",
      "2021-22",
      "2022-23",
      "2023-24",
      "2024-25",
      "2025-26"
    )
  )
  n_rows_1920 <- nrow(load_raw_fixture(
    "proms_annual",
    "2019-20",
    "annual"
  ))
  n_rows_2021 <- nrow(load_raw_fixture(
    "proms_annual",
    "2020-21",
    "annual"
  ))
  n_rows_2122 <- nrow(load_raw_fixture(
    "proms_annual",
    "2021-22",
    "annual"
  ))
  n_rows_2223 <- nrow(load_raw_fixture(
    "proms_annual",
    "2022-23",
    "annual"
  ))
  n_rows_2324 <- nrow(load_raw_fixture(
    "proms_annual",
    "2023-24",
    "annual"
  ))
  n_rows_2425 <- nrow(load_raw_fixture(
    "proms_annual",
    "2024-25",
    "annual"
  ))
  expect_gt(nrow(result), n_rows_1920)
  expect_gt(nrow(result), n_rows_2021)
  expect_gt(nrow(result), n_rows_2122)
  expect_gt(nrow(result), n_rows_2223)
  expect_gt(nrow(result), n_rows_2324)
  expect_gt(nrow(result), n_rows_2425)

  expect_named(result, expected_tidy_columns("proms_annual", "annual"))
})

test_that("tidy_dataset harmonises relabelled values (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2019-20", "annual")
  raw_list[["2019-20"]]$TherapyType[1] <- "50 Cognitive Behaviour Therapy (CBT)"
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_true("50_cognitive_behavioural_therapy" %in% result$variable_a)
  expect_false("50_cognitive_behaviour_therapy_cbt" %in% result$variable_a)
})

test_that("tidy_dataset returns a tibble (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_s3_class(result, "tbl_df")
})

test_that("tidy_dataset has expected columns (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expected_cols <- expected_tidy_columns("therapy_position_annual", "annual")

  expect_named(result, expected_cols, ignore.order = FALSE)
})

test_that("tidy_dataset has correct column order (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_equal(
    names(result)[1:3],
    c(
      "reporting_period",
      "start_date",
      "end_date"
    )
  )
})

test_that("tidy_dataset column types are correct (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_type(result$reporting_period, "character")
  expect_s3_class(result$start_date, "Date")
  expect_s3_class(result$end_date, "Date")
  expect_type(result$org_type, "character")
  expect_type(result$org_code, "character")
  expect_type(result$org_name, "character")
  expect_type(result$variable_type, "character")
  expect_type(result$variable_a, "character")
  expect_type(result$variable_b, "character")
  expect_type(result$measure_statistic, "character")
  expect_type(result$measure_name, "character")

  expect_true(is.numeric(result$value) || is.character(result$value))
})

test_that("tidy_dataset sets variable_type to therapy_type (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_true(all(result$variable_type == "therapy_type"))
})

test_that("tidy_dataset cleans therapy_type values (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_true("variable_a" %in% names(result))
  expect_true(all(grepl("^[a-z0-9_]+$", result$variable_a)))
})

test_that("tidy_dataset converts to long format (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  raw_fixture <- load_raw_fixture(
    "therapy_position_annual",
    "2024-25",
    "annual"
  )
  expect_gt(nrow(result), nrow(raw_fixture))
})

test_that("tidy_dataset snapshot test for column names (therapy_position_annual)", {
  raw_list <- load_raw_data("therapy_position_annual", "2024-25", "annual")
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_snapshot(names(result))
})

test_that("tidy_dataset handles all periods (therapy_position_annual)", {
  raw_list <- load_raw_data(
    "therapy_position_annual",
    c(
      "2019-20",
      "2020-21",
      "2021-22",
      "2022-23",
      "2023-24",
      "2024-25",
      "2025-26"
    ),
    "annual"
  )
  result <- tidy_dataset(raw_list, "therapy_position_annual", "annual")

  expect_setequal(
    unique(result$reporting_period),
    c(
      "2019-20",
      "2020-21",
      "2021-22",
      "2022-23",
      "2023-24",
      "2024-25",
      "2025-26"
    )
  )

  n_rows_1920 <- nrow(load_raw_fixture(
    "therapy_position_annual",
    "2019-20",
    "annual"
  ))
  n_rows_2021 <- nrow(load_raw_fixture(
    "therapy_position_annual",
    "2020-21",
    "annual"
  ))
  n_rows_2122 <- nrow(load_raw_fixture(
    "therapy_position_annual",
    "2021-22",
    "annual"
  ))
  n_rows_2223 <- nrow(load_raw_fixture(
    "therapy_position_annual",
    "2022-23",
    "annual"
  ))
  n_rows_2324 <- nrow(load_raw_fixture(
    "therapy_position_annual",
    "2023-24",
    "annual"
  ))
  n_rows_2425 <- nrow(load_raw_fixture(
    "therapy_position_annual",
    "2024-25",
    "annual"
  ))
  expect_gt(nrow(result), n_rows_1920)
  expect_gt(nrow(result), n_rows_2021)
  expect_gt(nrow(result), n_rows_2122)
  expect_gt(nrow(result), n_rows_2223)
  expect_gt(nrow(result), n_rows_2324)
  expect_gt(nrow(result), n_rows_2425)

  expect_named(
    result,
    expected_tidy_columns("therapy_position_annual", "annual")
  )
})

test_that("pivot_longer measure_cols exist in renamed raw data for some period", {
  # Catches measure_cols entries that can never be pivoted because they don't
  # match any column produced by clean_column_names + rename for any period
  # (e.g., a rename typo or a stale measure_cols entry).
  config_files <- c(
    annual = "tidy_annual_data_config.yml",
    monthly = "tidy_monthly_data_config.yml"
  )

  for (frequency in names(config_files)) {
    config_path <- system.file(
      "config",
      config_files[[frequency]],
      package = "nhstt"
    )
    raw_config <- yaml::read_yaml(config_path)

    for (dataset in names(raw_config$datasets)) {
      dataset_config <- raw_config$datasets[[dataset]]
      pivot_config <- dataset_config$pivot_longer

      if (is.null(pivot_config) || length(pivot_config) == 0) {
        next
      }

      raw_dir <- test_path("fixtures", frequency, dataset, "raw")
      periods <- tools::file_path_sans_ext(
        list.files(raw_dir, pattern = "\\.csv$")
      )

      available_cols <- character()
      for (period in periods) {
        df <- load_raw_fixture(dataset, period, frequency)

        if (isTRUE(dataset_config$clean_column_names)) {
          names(df) <- clean_str(names(df))
        }

        df <- rename_columns(df, dataset_config$rename, period = period)

        available_cols <- union(available_cols, names(df))
      }

      missing <- setdiff(pivot_config$measure_cols, available_cols)
      expect_equal(
        missing,
        character(0),
        info = paste0(
          "Dataset '",
          dataset,
          "' has measure_cols not found in any period's renamed columns: ",
          paste(missing, collapse = ", ")
        )
      )
    }
  }
})

test_that("tidy_dataset has expected columns (quarterly)", {
  for (dataset in c(
    "measures_icb_subicb_quarterly",
    "measures_provider_quarterly",
    "measures_subicb_provider_quarterly"
  )) {
    raw_data <- load_raw_data(dataset, "2026-27-q1", "quarterly")
    result <- tidy_dataset(raw_data, dataset, "quarterly")

    expect_named(
      result,
      expected_tidy_columns(dataset, "quarterly"),
      ignore.order = FALSE
    )
  }
})

test_that("tidy_dataset column types are correct (quarterly)", {
  raw_data <- load_raw_data(
    "measures_icb_subicb_quarterly",
    "2026-27-q1",
    "quarterly"
  )
  result <- tidy_dataset(raw_data, "measures_icb_subicb_quarterly", "quarterly")

  expect_type(result$reporting_period, "character")
  expect_s3_class(result$start_date, "Date")
  expect_s3_class(result$end_date, "Date")
  expect_type(result$variable_type, "character")
  expect_type(result$value, "double")
})

test_that("tidy_dataset keeps one organisation level per file (quarterly)", {
  levels <- list(
    measures_icb_subicb_quarterly = c(
      "England",
      "CommissioningRegion",
      "ICB",
      "SubICB"
    ),
    measures_provider_quarterly = "Provider",
    measures_subicb_provider_quarterly = "SubICB-Provider"
  )

  for (dataset in names(levels)) {
    raw_data <- load_raw_data(dataset, "2026-27-q1", "quarterly")
    result <- tidy_dataset(raw_data, dataset, "quarterly")

    expect_setequal(unique(result$org_type), levels[[dataset]])
  }
})

test_that("tidy_dataset parses both date formats (quarterly)", {
  raw_data <- load_raw_data(
    "measures_icb_subicb_quarterly",
    c("2026-27-q1", "2025-26-q3"),
    "quarterly"
  )
  result <- tidy_dataset(raw_data, "measures_icb_subicb_quarterly", "quarterly")

  q1 <- result[result$reporting_period == "2026-27-q1", ]
  q3 <- result[result$reporting_period == "2025-26-q3", ]
  expect_equal(unique(q1$start_date), as.Date("2026-04-01"))
  expect_equal(unique(q1$end_date), as.Date("2026-06-30"))
  expect_equal(unique(q3$start_date), as.Date("2025-10-01"))
  expect_equal(unique(q3$end_date), as.Date("2025-12-31"))
})

test_that("tidy_dataset replaces placeholders with NA (quarterly)", {
  raw_data <- load_raw_data(
    "measures_icb_subicb_quarterly",
    "2026-27-q1",
    "quarterly"
  )
  result <- tidy_dataset(raw_data, "measures_icb_subicb_quarterly", "quarterly")

  england <- result[result$org_type == "England", ]
  expect_true(all(is.na(england$icb_code)))
  expect_true(all(is.na(england$icb_name)))
  expect_true(all(is.na(england$provider_code)))

  character_values <- unlist(result[vapply(result, is.character, logical(1))])
  expect_false(any(
    character_values %in% c("null", "All_ICB", "All_SubICB", "All_Provider")
  ))
})

test_that("tidy_dataset recodes Religion null to None (quarterly)", {
  raw_data <- load_raw_data(
    "measures_icb_subicb_quarterly",
    c("2026-27-q1", "2025-26-q3"),
    "quarterly"
  )
  result <- tidy_dataset(raw_data, "measures_icb_subicb_quarterly", "quarterly")

  religion <- result[result$variable_type == "Religion", ]
  expect_setequal(religion$reporting_period, c("2026-27-q1", "2025-26-q3"))
  expect_true(all(religion$variable_a == "None"))
})

test_that("tidy_dataset splits measure_statistic and measure_name (quarterly)", {
  raw_data <- load_raw_data(
    "measures_icb_subicb_quarterly",
    "2026-27-q1",
    "quarterly"
  )
  result <- tidy_dataset(raw_data, "measures_icb_subicb_quarterly", "quarterly")

  sample <- result[result$measure_id == "M001", ]
  expect_equal(unique(sample$measure_statistic), "count")
  expect_equal(unique(sample$measure_name), "referrals_received")
})
