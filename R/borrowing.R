#' What a new mortgage costs
#'
#' The average rate that households pay on new loans to buy a home, whatever the
#' length of the fix. It is the ECB's "composite cost-of-borrowing indicator" for
#' house purchase: the rates on each kind of loan, weighted by the amounts lent
#' over the last 24 months. For what companies pay, use [ecb_lending_rates()].
#'
#' The ECB's own name for this series:
#'
#' `r series_help("ecb_mortgage_rates")`
#'
#' It labels the area "Euro area (changing composition)", which means the
#' countries that used the euro at the time: 21 since Bulgaria joined on 1 January
#' 2026.
#'
#' @param country One or more codes: `"U2"` for the euro area (the default), or a
#'   country that uses the euro. They are `"AT"`, `"BE"`, `"BG"`, `"CY"`, `"DE"`,
#'   `"EE"`, `"ES"`, `"FI"`, `"FR"`, `"GR"`, `"HR"`, `"IE"`, `"IT"`, `"LT"`,
#'   `"LU"`, `"LV"`, `"MT"`, `"NL"`, `"PT"`, `"SI"` and `"SK"`. Some start later
#'   than January 2003.
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date` (the first day of the month),
#'   `country` and `value`, in per cent a year.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_mortgage_rates(c("U2", "DE", "FR"), from = "2024"))
#' options(op)
#' }
ecb_mortgage_rates <- function(country = "U2", from = NULL, to = NULL, cache = TRUE) {
  ecb_series("ecb_mortgage_rates", code = check_country(country), label = "country",
             from = from, to = to, cache = cache)
}


#' What companies pay to borrow
#'
#' The average rate that companies, other than banks and other financial firms,
#' pay on overdrafts and on new loans of every size and length. It is the ECB's
#' "composite cost-of-borrowing indicator" for corporations: the rates on each
#' kind of loan, weighted by the amounts lent over the last 24 months. Loans to
#' households are not in it. For those to buy a home, use [ecb_mortgage_rates()].
#'
#' The ECB's own name for this series:
#'
#' `r series_help("ecb_lending_rates")`
#'
#' It labels the area "Euro area (changing composition)", which means the
#' countries that used the euro at the time: 21 since Bulgaria joined on 1 January
#' 2026.
#'
#' Up to version 0.1.5 this function returned another series by mistake: the rate
#' on consumer loans to households at a variable rate, or fixed for up to a year.
#'
#' @inheritParams ecb_mortgage_rates
#'
#' @return A data frame with the columns `date` (the first day of the month),
#'   `country` and `value`, in per cent a year.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_lending_rates(from = "2024"))
#' options(op)
#' }
ecb_lending_rates <- function(country = "U2", from = NULL, to = NULL, cache = TRUE) {
  ecb_series("ecb_lending_rates", code = check_country(country), label = "country",
             from = from, to = to, cache = cache)
}


#' The money supply of the euro area
#'
#' The amount of M1, M2 or M3 at the end of each month. It is not adjusted for the
#' season. For M3 with the adjustment, use
#' `ecb_get("BSI", "M.U2.Y.V.M30.X.1.U2.2300.Z01.E")`.
#'
#' Growth worked out from these amounts is not the growth that the ECB announces. The
#' ECB leaves out changes that do not come from transactions, such as movements in
#' exchange rates and reclassifications. In October 2026 M3 was 4.0 per cent larger than
#' a year before, and the ECB's rate was 3.6. For that rate, use
#' `ecb_get("BSI", "M.U2.Y.V.M30.X.I.U2.2300.Z01.A")`, with `M10` in place of `M30` for
#' M1.
#'
#' The ECB's own names for these series:
#'
#' `r series_help("ecb_money_supply")`
#'
#' It labels the area "Euro area (changing composition)", which means the
#' countries that used the euro at the time. Bulgaria is in it from January 2026.
#' The euro began in 1999, so the figures from 1980 to 1998 are for countries that
#' were yet to use it.
#'
#' @param aggregate One of `"M3"` (the default), `"M2"` or `"M1"`.
#' @inheritParams ecb_get
#'
#' @return A data frame with the columns `date` (the first day of the month) and
#'   `value`, in EUR million.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try(ecb_money_supply("M1", from = "2024"))
#' options(op)
#' }
ecb_money_supply <- function(aggregate = c("M3", "M2", "M1"), from = NULL, to = NULL, cache = TRUE) {
  aggregate <- check_choice(aggregate, series_options("ecb_money_supply"), "aggregate")
  ecb_series("ecb_money_supply", aggregate, from = from, to = to, cache = cache)
}
