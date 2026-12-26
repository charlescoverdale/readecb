#' Euro short-term rate (ESTR)
#'
#' Returns the euro short-term rate (ESTR), the ECB's benchmark overnight
#' interest rate, for each trading day since 1 October 2019. It replaced EONIA.
#'
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date.}
#'   \item{value}{Numeric. Rate in percent per annum.}
#' }
#'
#' @family interest rates
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_estr(from = "2024-01")
#' })
#' options(op)
#' }
ecb_estr <- function(from = NULL, to = NULL, cache = TRUE) {
  cli::cli_progress_step("Fetching ESTR data")
  df <- ecb_fetch(
    "EST", "B.EU000A2X2A25.WT",
    from = from, to = to, cache = cache
  )
  cli::cli_progress_done()
  ecb_tidy(df)
}
