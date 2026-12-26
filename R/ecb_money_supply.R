#' Euro area monetary aggregates
#'
#' Returns the amounts of M1, M2 or M3 outstanding in the euro area at the end of
#' each month. They are not seasonally adjusted. For the adjusted series the ECB
#' quotes in its press releases, use
#' `ecb_get("BSI", "M.U2.Y.V.M30.X.1.U2.2300.Z01.E")`.
#'
#' @param aggregate One of `"M3"` (default), `"M2"`, or `"M1"`.
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date. First day of the month.}
#'   \item{value}{Numeric. Outstanding amount in millions of euros.}
#' }
#'
#' @family credit
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_money_supply("M3", from = "2020-01")
#' })
#' options(op)
#' }
ecb_money_supply <- function(aggregate = c("M3", "M2", "M1"),
                             from = NULL, to = NULL, cache = TRUE) {
  aggregate <- match.arg(aggregate)
  item_code <- switch(aggregate, M1 = "M10", M2 = "M20", M3 = "M30")

  cli::cli_progress_step("Fetching {aggregate} data")
  key <- paste0("M.U2.N.V.", item_code, ".X.1.U2.2300.Z01.E")
  df <- ecb_fetch("BSI", key, from = from, to = to, cache = cache)
  cli::cli_progress_done()
  ecb_tidy(df)
}
