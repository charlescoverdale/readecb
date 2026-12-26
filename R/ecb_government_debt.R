#' Euro area government debt-to-GDP ratio
#'
#' Returns the annual general government consolidated gross debt as a
#' percentage of GDP at the end of each year, from the ECB's government finance
#' statistics dataset (GFS). It covers the 21 countries that use the euro now
#' over the whole period.
#'
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date. 1 January of each year.}
#'   \item{value}{Numeric. Government debt as a percentage of GDP.}
#' }
#'
#' @family macro
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_government_debt(from = "2000")
#' })
#' options(op)
#' }
ecb_government_debt <- function(from = NULL, to = NULL, cache = TRUE) {
  cli::cli_progress_step("Fetching government debt-to-GDP ratio")
  df <- ecb_fetch(
    "GFS", "A.N.I10.W0.S13.S1.C.L.LE.GD.T._Z.XDC_R_B1GQ._T.F.V.N._T",
    from = from, to = to, cache = cache
  )
  cli::cli_progress_done()
  ecb_tidy(df)
}
