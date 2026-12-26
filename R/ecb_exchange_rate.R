#' Euro exchange rates
#'
#' Returns the ECB's exchange rates for one or more currencies against the euro:
#' the average of the month, or the rate at 14:15 Central European Time on each
#' trading day.
#'
#' Some currencies have ended, or are no longer quoted. [list_exchange_rates()]
#' gives the last month of each.
#'
#' @param currency Character vector of ISO 4217 currency codes (e.g. `"USD"`,
#'   `"GBP"`). Use [list_exchange_rates()] to see available currencies.
#' @param frequency One of `"monthly"` (default) or `"daily"`.
#' @param from,to Optional first and last period: a year (`"2024"`), quarter
#'   (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`.
#'   Both ends are included.
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{date}{Date.}
#'   \item{currency}{Character. ISO currency code.}
#'   \item{value}{Numeric. Units of foreign currency per euro.}
#' }
#'
#' @family exchange rates
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   ecb_exchange_rate("USD", from = "2024-01")
#'   ecb_exchange_rate(c("USD", "GBP", "JPY"), from = "2024-01")
#' })
#' options(op)
#' }
ecb_exchange_rate <- function(currency = "USD",
                              frequency = c("monthly", "daily"),
                              from = NULL, to = NULL, cache = TRUE) {
  frequency <- match.arg(frequency)

  if (is.character(currency)) currency <- unique(toupper(trimws(currency)))
  valid_codes <- list_exchange_rates()$code
  bad <- setdiff(currency, valid_codes)
  if (length(currency) == 0L || length(bad) > 0L) {
    cli::cli_abort(c(
      if (length(currency) == 0L) "{.arg currency} is empty." else
        "The ECB has no exchange rate for {.val {bad}}.",
      "i" = "Run {.fn list_exchange_rates} to see available currencies."
    ))
  }

  freq_code <- if (frequency == "monthly") "M" else "D"
  currency_key <- paste(currency, collapse = "+")

  cli::cli_progress_step("Fetching ECB exchange rates")
  key <- paste0(freq_code, ".", currency_key, ".EUR.SP00.A")
  df <- ecb_fetch("EXR", key, from = from, to = to, cache = cache)
  cli::cli_progress_done()

  ecb_warn_missing(currency, df$CURRENCY, "currency")
  ecb_tidy(df, list(currency = df$CURRENCY), sort(currency))
}
