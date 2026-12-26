#' EURIBOR interbank lending rates
#'
#' Returns the monthly average of EURIBOR (Euro Interbank Offered Rate) at one or
#' more tenors. EURIBOR is the benchmark rate at which euro area banks lend to
#' each other, and a reference rate for mortgages, loans and derivatives.
#'
#' @param tenor One or more of `"1M"` (1 month), `"3M"` (default), `"6M"`,
#'   or `"12M"`.
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date. First day of the month.}
#'   \item{tenor}{Character. EURIBOR maturity.}
#'   \item{value}{Numeric. Rate in percent per annum.}
#' }
#'
#' @family interest rates
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_euribor("3M", from = "2022-01")
#'   ecb_euribor(c("1M", "3M", "6M", "12M"), from = "2024-01")
#' })
#' options(op)
#' }
ecb_euribor <- function(tenor = "3M", from = NULL, to = NULL, cache = TRUE) {
  tenor_map <- c(
    "1M"  = "EURIBOR1MD_",
    "3M"  = "EURIBOR3MD_",
    "6M"  = "EURIBOR6MD_",
    "12M" = "EURIBOR1YD_"
  )

  valid <- names(tenor_map)
  if (is.character(tenor)) tenor <- unique(toupper(trimws(tenor)))
  if (length(tenor) == 0L || !all(tenor %in% valid)) {
    cli::cli_abort("{.arg tenor} must be one or more of {.val {valid}}.")
  }

  fm_ids <- unname(tenor_map[tenor])
  fm_key <- paste(fm_ids, collapse = "+")

  cli::cli_progress_step("Fetching EURIBOR data")
  key <- paste0("M.U2.EUR.RT.MM.", fm_key, ".HSTA")
  df <- ecb_fetch("FM", key, from = from, to = to, cache = cache)
  cli::cli_progress_done()

  got <- names(tenor_map)[match(df$PROVIDER_FM_ID, tenor_map)]
  ecb_warn_missing(tenor, got, "tenor")
  ecb_tidy(df, list(tenor = got), valid)
}
