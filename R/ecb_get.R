#' Fetch any ECB dataflow
#'
#' Fetches any of the ECB's data by dataflow and key. [list_ecb_dataflows()]
#' lists the dataflows. The key has one code for each dimension, separated by
#' dots. Leave a dimension empty for all its values, and join several with `+`.
#' The key of every series is on its page at <https://data.ecb.europa.eu>.
#'
#' @param dataflow Character. The dataflow identifier (e.g. `"EXR"`, `"FM"`).
#' @param key Character. The SDMX dimension key (e.g.
#'   `"M.USD.EUR.SP00.A"`).
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with one row per observation. `TIME_PERIOD` is the first
#'   day of each period, as a `Date`, and `OBS_VALUE` is numeric. The other
#'   columns are the dimensions of the dataflow, as text.
#'
#' @family data access
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   # Fetch EUR/USD monthly exchange rate
#'   ecb_get("EXR", "M.USD.EUR.SP00.A", from = "2024-01")
#' })
#' options(op)
#' }
ecb_get <- function(dataflow, key, from = NULL, to = NULL, cache = TRUE) {
  cli::cli_progress_step("Fetching {dataflow} data")
  df <- ecb_fetch(dataflow, key, from = from, to = to, cache = cache)
  cli::cli_progress_done()

  period <- df$TIME_PERIOD
  df$TIME_PERIOD <- parse_ecb_date(period)
  if (anyNA(df$TIME_PERIOD)) {
    odd <- unique(period[is.na(df$TIME_PERIOD)])
    cli::cli_warn("Could not turn {length(odd)} period{?s} into {?a date/dates}: {.val {odd}}.")
  }
  df
}
