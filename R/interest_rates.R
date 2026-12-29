#' The three key interest rates of the European Central Bank
#'
#' What the ECB pays banks on overnight deposits, what it charges them for a week
#' (the main refinancing rate) and what it charges overnight (the marginal
#' lending rate), for every calendar day since 1 January 1999. From 28 June 2000
#' to 14 October 2008 the main refinancing rate is the minimum bid rate of the
#' ECB's auctions.
#'
#' The ECB's own names for these series:
#'
#' `r series_help("ecb_policy_rates")`
#'
#' It labels the area "Euro area (changing composition)": the rates are the same in
#' every country that uses the euro on the day.
#'
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date`, `rate` (`"Deposit facility
#'   rate"`, `"Main refinancing rate"` or `"Marginal lending rate"`) and `value`,
#'   in per cent a year.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_policy_rates(from = "2022"))
#' options(op)
#' }
ecb_policy_rates <- function(from = NULL, to = NULL, cache = TRUE) {
  out <- ecb_series("ecb_policy_rates", series_options("ecb_policy_rates"), label = "rate",
                    from = from, to = to, cache = cache)
  out <- out[order(out$date, out$rate), , drop = FALSE]
  rownames(out) <- NULL
  out
}


#' The euro short-term rate (ESTR)
#'
#' What banks in the euro area pay to borrow overnight without security, for each
#' trading day since 1 October 2019.
#'
#' The ECB's own name for this series:
#'
#' `r series_help("ecb_estr")`
#'
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date` and `value`, in per cent a year.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_estr(from = "2024-01"))
#' options(op)
#' }
ecb_estr <- function(from = NULL, to = NULL, cache = TRUE) {
  ecb_series("ecb_estr", from = from, to = to, cache = cache)
}


#' Euribor, by month
#'
#' What banks pay to borrow euro without security for one to twelve months, from
#' other banks and large lenders: the average of each month, since January 1994.
#' Euribor itself was first published on 30 December 1998, and the ECB does not say
#' in these series where the figures before that come from.
#'
#' Euribor belongs to the European Money Markets Institute, and the ECB gets it from
#' a commercial supplier, Refinitiv. The ECB's permission to use its own statistics
#' freely does not cover it.
#'
#' The ECB's own names for these series:
#'
#' `r series_help("ecb_euribor")`
#'
#' It labels the area "Euro area (changing composition)". There is one rate for the
#' whole market, and none for single countries.
#'
#' @param tenor One or more of `"1M"`, `"3M"` (the default), `"6M"` and `"12M"`.
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date` (the first day of the month),
#'   `tenor` and `value`, in per cent a year.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_euribor(c("3M", "12M"), from = "2024"))
#' options(op)
#' }
ecb_euribor <- function(tenor = "3M", from = NULL, to = NULL, cache = TRUE) {
  tenor <- check_choice(tenor, series_options("ecb_euribor"), "tenor", several = TRUE, upper = TRUE)
  ecb_series("ecb_euribor", tenor, label = "tenor", from = from, to = to, cache = cache)
}


#' The yield curve of euro area government bonds rated AAA
#'
#' The ECB fits a curve to the prices of bonds of euro area governments with the
#' best credit rating, for each trading day since 6 September 2004. The yields
#' are zero-coupon spot rates, continuously compounded, so they differ a little
#' from the yields to maturity in the press. Bonds of governments with a lower
#' rating are not in it.
#'
#' The ECB's own name for the ten-year rate:
#'
#' `r series_help("ecb_yield_curve")`
#'
#' It labels the area "Euro area (changing composition)", which means the
#' countries that used the euro on the day.
#'
#' @param tenor One or more maturities from `"3M"` to `"30Y"`, in years and
#'   months, such as `"6M"`, `"2Y"`, `"10Y"` (the default) or `"1Y6M"`. `"18M"` is the
#'   same as `"1Y6M"`, and comes back with that name, which is the ECB's.
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date`, `tenor` and `value`, in per cent
#'   a year. Shorter maturities come first.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_yield_curve(c("2Y", "10Y"), from = "2026-12"))
#' options(op)
#' }
ecb_yield_curve <- function(tenor = "10Y", from = NULL, to = NULL, cache = TRUE) {
  if (is.character(tenor)) tenor <- toupper(trimws(tenor))
  # The ECB writes 12 months as 1Y and 18 as 1Y6M. ecb_euribor() has 12M, so take both.
  long <- grepl("^[1-9][0-9]{1,2}M$", tenor)
  n    <- as.integer(sub("M", "", tenor[long]))
  tenor[long] <- paste0(ifelse(n >= 12L, paste0(n %/% 12L, "Y"), ""), ifelse(n %% 12L > 0L, paste0(n %% 12L, "M"), ""))
  tenor  <- unique(tenor)
  months <- tenor_months(tenor)
  if (length(tenor) == 0L || anyNA(months) || any(months < 3L | months > 360L)) {
    cli::cli_abort("{.arg tenor} must be from {.val 3M} to {.val 30Y}, in years and months, such as {.val 10Y} or {.val 1Y6M}.",
                   call = NULL)
  }
  ecb_series("ecb_yield_curve", code = tenor[order(months)], label = "tenor", from = from, to = to, cache = cache)
}

# "1Y6M" is 18 months. NA for anything the ECB does not write that way.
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
