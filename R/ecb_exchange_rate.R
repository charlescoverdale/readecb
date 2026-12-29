# Every currency the ECB has a rate for. test-live.R compares the list with the
# ECB's own.
CURRENCIES <- c(
  AUD = "Australian dollar", BRL = "Brazilian real", CAD = "Canadian dollar", CHF = "Swiss franc",
  CNY = "Chinese yuan renminbi", CZK = "Czech koruna", DKK = "Danish krone", GBP = "Pound sterling",
  HKD = "Hong Kong dollar", HUF = "Hungarian forint", IDR = "Indonesian rupiah", ILS = "Israeli shekel",
  INR = "Indian rupee", ISK = "Icelandic krona", JPY = "Japanese yen", KRW = "South Korean won",
  MXN = "Mexican peso", MYR = "Malaysian ringgit", NOK = "Norwegian krone", NZD = "New Zealand dollar",
  PHP = "Philippine peso", PLN = "Polish zloty", RON = "Romanian leu", SEK = "Swedish krona",
  SGD = "Singapore dollar", THB = "Thai baht", TRY = "Turkish lira", USD = "US dollar",
  ZAR = "South African rand"
)
# No longer published, with the last month.
OLD_CURRENCIES <- c(
  ARS = "Argentine peso, October 2020", BGN = "Bulgarian lev, December 2025", CYP = "Cyprus pound, December 2007",
  DZD = "Algerian dinar, October 2020", EEK = "Estonian kroon, December 2010", GRD = "Greek drachma, December 2000",
  HRK = "Croatian kuna, December 2022", LTL = "Lithuanian litas, December 2014", LVL = "Latvian lats, December 2013",
  MAD = "Moroccan dirham, October 2020", MTL = "Maltese lira, December 2007", RUB = "Russian rouble, February 2022",
  SIT = "Slovenian tolar, December 2006", SKK = "Slovak koruna, December 2008", TWD = "New Taiwan dollar, October 2020"
)

#' Exchange rates of the euro
#'
#' How much of a currency one euro buys: the ECB's reference rate of each trading
#' day, or the average of each month, since January 1999. Some currencies start in
#' 2000. The ECB publishes the rates for information, and strongly discourages using
#' them for transactions.
#'
#' The ECB's own names for the series of the US dollar:
#'
#' `r series_help("ecb_exchange_rate")`
#'
#' @section Currencies:
#' `r paste0(CURRENCIES, " (", names(CURRENCIES), ")", collapse = ", ")`.
#'
#' These have ended, or the ECB no longer publishes them. The month is the last
#' one with an average:
#' `r paste0(sub(", ", " (", OLD_CURRENCIES), ", ", names(OLD_CURRENCIES), ")", collapse = ", ")`.
#'
#' The ECB calls its rates for ARS, DZD, MAD and TWD indicative, not reference rates.
#' It had none for the Icelandic krona from 4 December 2008 to 31 January 2018.
#'
#' @param currency One or more three-letter codes, such as `"USD"` (the default)
#'   or `"GBP"`. They are listed below.
#' @param frequency `"monthly"` (the default) or `"daily"`.
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date` (for monthly averages, the first
#'   day of the month), `currency` and `value`: units of the currency for one
#'   euro. There are no rates at weekends and on days when the ECB is closed.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_exchange_rate(c("USD", "GBP"), from = "2024"))
#' options(op)
#' }
ecb_exchange_rate <- function(currency = "USD", frequency = c("monthly", "daily"),
                              from = NULL, to = NULL, cache = TRUE) {
  currency  <- check_choice(currency, c(names(CURRENCIES), names(OLD_CURRENCIES)), "currency",
                            several = TRUE, upper = TRUE)
  frequency <- check_choice(frequency, series_options("ecb_exchange_rate"), "frequency")
  ecb_series("ecb_exchange_rate", frequency, sort(currency), "currency", from, to, cache)
}
