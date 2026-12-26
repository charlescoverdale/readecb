#' Lending interest rates to non-financial corporations
#'
#' Returns the ECB's composite cost-of-borrowing indicator for loans to
#' non-financial corporations: what companies pay on new loans of every length,
#' weighted by a moving average of the amounts lent.
#'
#' @param country Character vector of country codes: `"U2"` for the euro area
#'   (default), or two-letter codes such as `"DE"`, `"FR"`, `"IT"`, `"ES"`.
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date. First day of the month.}
#'   \item{country}{Character. Country or area code.}
#'   \item{value}{Numeric. Interest rate in percent per annum.}
#' }
#'
#' @family credit
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_lending_rates(from = "2015-01")
#' })
#' options(op)
#' }
ecb_lending_rates <- function(country = "U2", from = NULL, to = NULL,
                              cache = TRUE) {
  country <- ecb_countries(country)
  cli::cli_progress_step("Fetching lending rate data")
  key <- paste0("M.", paste(country, collapse = "+"), ".B.A2I.AM.R.A.2240.EUR.N")
  df <- ecb_fetch("MIR", key, from = from, to = to, cache = cache)
  cli::cli_progress_done()

  ecb_warn_missing(country, df$REF_AREA, "country")
  ecb_tidy(df, list(country = df$REF_AREA), sort(country))
}
