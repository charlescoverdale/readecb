#' Euro area unemployment rate
#'
#' Returns the monthly harmonised unemployment rate for the euro area from the
#' ECB's labour force statistics dataset (LFSI). It is the share of the labour
#' force aged 15 to 74, seasonally adjusted, for the 21 countries that use the
#' euro now over the whole period.
#'
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date. First day of the month.}
#'   \item{value}{Numeric. Unemployment rate as a percentage.}
#' }
#'
#' @family macro
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_unemployment(from = "2020-01")
#' })
#' options(op)
#' }
ecb_unemployment <- function(from = NULL, to = NULL, cache = TRUE) {
  cli::cli_progress_step("Fetching euro area unemployment rate")
  df <- ecb_fetch(
    "LFSI", "M.I10.S.UNEHRT.TOTAL0.15_74.T",
    from = from, to = to, cache = cache
  )
  cli::cli_progress_done()
  ecb_tidy(df)
}
