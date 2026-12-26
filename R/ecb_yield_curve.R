#' Euro area government bond yield curve
#'
#' Returns the ECB's fitted yield curve for euro area government bonds rated AAA,
#' at one or more tenors, for each trading day since 6 September 2004. The
#' yields are zero-coupon spot rates, continuously compounded, from a Svensson
#' model, so they differ from the yields to maturity quoted in the press.
#'
#' @param tenor Character vector of tenors from `"3M"` to `"30Y"`, in years and
#'   months: `"6M"`, `"2Y"`, `"10Y"` (the default), `"1Y6M"`.
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date.}
#'   \item{tenor}{Character. Residual maturity.}
#'   \item{value}{Numeric. Spot rate in percent per annum.}
#' }
#'
#' @family data access
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_yield_curve("10Y", from = "2023-01")
#'   ecb_yield_curve(c("2Y", "10Y"), from = "2022-01")
#' })
#' options(op)
#' }
ecb_yield_curve <- function(tenor = "10Y", from = NULL, to = NULL,
                            cache = TRUE) {
  if (is.character(tenor)) tenor <- unique(toupper(trimws(tenor)))
  months <- tenor_months(tenor)
  if (length(tenor) == 0L || anyNA(months) || any(months < 3L | months > 360L)) {
    cli::cli_abort("{.arg tenor} must be from {.val 3M} to {.val 30Y}, in years and months, such as {.val 10Y} or {.val 1Y6M}.")
  }
  tenor_key <- paste(paste0("SR_", tenor), collapse = "+")

  cli::cli_progress_step("Fetching yield curve data")
  key <- paste0("B.U2.EUR.4F.G_N_A.SV_C_YM.", tenor_key)
  df <- ecb_fetch("YC", key, from = from, to = to, cache = cache)
  cli::cli_progress_done()

  got <- sub("^SR_", "", df$DATA_TYPE_FM)
  ecb_warn_missing(tenor, got, "tenor")
  ecb_tidy(df, list(tenor = got), tenor[order(months)])
}

# "1Y6M" is 18 months. NA for anything the ECB does not write that way.
#' @noRd
tenor_months <- function(tenor) {
  ok <- grepl("^([1-9][0-9]?Y([1-9]|1[01])M|[1-9][0-9]?Y|[1-9]M|1[01]M)$", tenor)
  part <- function(unit) {
    has <- ok & grepl(unit, tenor, fixed = TRUE)
    out <- integer(length(tenor))
    out[has] <- as.integer(sub(paste0("^.*?([0-9]+)", unit, ".*$"), "\\1", tenor[has], perl = TRUE))
    out
  }
  ifelse(ok, 12L * part("Y") + part("M"), NA_integer_)
}
