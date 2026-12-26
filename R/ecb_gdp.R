#' Euro area GDP
#'
#' Returns quarterly real GDP for the euro area from the ECB's national
#' accounts dataset (MNA). The figures are adjusted for seasons and working
#' days, and cover the 21 countries that use the euro now over the whole period.
#'
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date. First day of the quarter.}
#'   \item{value}{Numeric. GDP in the quarter in millions of euros
#'     (chain-linked volumes). It is not at an annual rate.}
#' }
#'
#' @family macro
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_gdp(from = "2020")
#' })
#' options(op)
#' }
ecb_gdp <- function(from = NULL, to = NULL, cache = TRUE) {
  cli::cli_progress_step("Fetching euro area GDP")
  df <- ecb_fetch(
    "MNA", "Q.Y.I10.W2.S1.S1.B.B1GQ._Z._Z._Z.EUR.LR.N",
    from = from, to = to, cache = cache
  )
  cli::cli_progress_done()
  ecb_tidy(df)
}
