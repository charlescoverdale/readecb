#' Inflation in the euro area and each country of the EU
#'
#' The Harmonised Index of Consumer Prices (HICP), for all goods and services. The
#' national statistics offices and Eurostat work it out in the same way for every
#' country.
#'
#' The ECB's own names for these series:
#'
#' `r series_help("ecb_hicp")`
#'
#' It labels the area "Euro area (Member States and Institutions of the Euro Area)
#' changing composition", which means the countries that used the euro at the time:
#' 21 since Bulgaria joined on 1 January 2026. The euro began in 1999: the years
#' before are for the 11 countries that started it. For the 21 of today throughout, use
#' `country = "I10"`. Its index starts in December 1999 and its annual rate in December
#' 2000.
#'
#' The index starts in 1996 or later, and the annual rate a year after it. The older
#' dataflow `ICP` stops in December 2025 and is not used.
#'
#' @param country One or more codes: `"U2"` for the euro area (the default), or a
#'   country of the EU, such as `"DE"`. Greece is `"GR"`.
#' @param measure One of:
#'   * `"annual_rate"` (the default): change on the same month a year before
#'   * `"index"`: the index itself, where the average of 2025 is 100
#'   * `"monthly_rate"`: change on the month before. The ECB does not have it, so
#'     it is worked out from the index, to one decimal place. It is not adjusted
#'     for the season
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date` (the first day of the month),
#'   `country` and `value`: per cent, or the index.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_hicp(c("U2", "DE", "FR"), from = "2026"))
#' options(op)
#' }
ecb_hicp <- function(country = "U2", measure = c("annual_rate", "index", "monthly_rate"),
                     from = NULL, to = NULL, cache = TRUE) {
  country <- check_country(country)
  measure <- check_choice(measure, c("annual_rate", "index", "monthly_rate"), "measure")
  if (measure != "monthly_rate") {
    return(ecb_series("ecb_hicp", measure, country, "country", from, to, cache))
  }

  # The rate of the first month needs the index of the month before.
  range <- fit_range(check_range(from, to), "M")
  start <- if (!is.null(range$from)) period_start(range$from)
  index <- ecb_series("ecb_hicp", "index", country, "country",
                      if (!is.null(start)) format(start - 1L, "%Y-%m"), range$to, cache)
  out <- monthly_rate(index)
  if (!is.null(start)) out <- out[out$date >= start, , drop = FALSE]
  rownames(out) <- NULL
  warn_missing(intersect(country, index$country), out$country, "country")
  out
}

# Only for a month that follows straight on the one before: after a gap in the
# index there is no rate, and not one for several months.
monthly_rate <- function(index) {
  month  <- 12L * as.integer(format(index$date, "%Y")) + as.integer(format(index$date, "%m"))
  before <- match(paste(index$country, month - 1L), paste(index$country, month))
  index$value <- round(100 * (index$value / index$value[before] - 1), 1)
  index[!is.na(before), , drop = FALSE]
}
