#' List available exchange rate currencies
#'
#' Returns the currencies for which the ECB publishes an exchange rate against
#' the euro, including those that have ended or are no longer quoted. No network
#' call is made.
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{code}{Character. ISO 4217 currency code.}
#'   \item{currency}{Character. Currency name.}
#'   \item{last}{Date. The last month with a rate, or `NA` if the ECB still
#'     publishes it.}
#' }
#'
#' @family exchange rates
#' @export
#' @examples
#' list_exchange_rates()
#'
#' # Currencies with no current rate
#' subset(list_exchange_rates(), !is.na(last))
list_exchange_rates <- function() {
  current <- c(
    USD = "US dollar", JPY = "Japanese yen", GBP = "Pound sterling",
    CHF = "Swiss franc", AUD = "Australian dollar", CAD = "Canadian dollar",
    SEK = "Swedish krona", NOK = "Norwegian krone", DKK = "Danish krone",
    NZD = "New Zealand dollar", CNY = "Chinese yuan renminbi",
    HKD = "Hong Kong dollar", SGD = "Singapore dollar",
    KRW = "South Korean won", THB = "Thai baht", MYR = "Malaysian ringgit",
    PHP = "Philippine peso", IDR = "Indonesian rupiah", INR = "Indian rupee",
    BRL = "Brazilian real", MXN = "Mexican peso", ZAR = "South African rand",
    TRY = "Turkish lira", PLN = "Polish zloty", CZK = "Czech koruna",
    HUF = "Hungarian forint", RON = "Romanian leu", ISK = "Icelandic krona",
    ILS = "Israeli shekel"
  )
  ended <- c(
    BGN = "Bulgarian lev", HRK = "Croatian kuna", RUB = "Russian rouble",
    LTL = "Lithuanian litas", LVL = "Latvian lats", EEK = "Estonian kroon",
    SKK = "Slovak koruna", CYP = "Cyprus pound", MTL = "Maltese lira",
    SIT = "Slovenian tolar", GRD = "Greek drachma",
    TWD = "New Taiwan dollar", ARS = "Argentine peso",
    DZD = "Algerian dinar", MAD = "Moroccan dirham"
  )
  last <- c(
    BGN = "2025-12", HRK = "2022-12", RUB = "2022-02", LTL = "2014-12",
    LVL = "2013-12", EEK = "2010-12", SKK = "2008-12", CYP = "2007-12",
    MTL = "2007-12", SIT = "2006-12", GRD = "2000-12", TWD = "2020-10",
    ARS = "2020-10", DZD = "2020-10", MAD = "2020-10"
  )
  all <- c(current, ended)
  data.frame(
    code     = names(all),
    currency = unname(all),
    last     = as.Date(c(rep(NA_character_, length(current)),
                         paste0(last[names(ended)], "-01")), format = "%Y-%m-%d"),
    stringsAsFactors = FALSE
  )
}


#' List available ECB dataflows
#'
#' Fetches the full list of dataflows from the ECB Data Portal. Each dataflow
#' corresponds to a dataset that can be queried with [ecb_get()].
#'
#' @param cache Logical. Use cached data if available (default `TRUE`).
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{dataflow_id}{Character. The dataflow identifier.}
#'   \item{name}{Character. Human-readable name.}
#' }
#'
#' @family data access
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   list_ecb_dataflows()
#' })
#' options(op)
#' }
list_ecb_dataflows <- function(cache = TRUE) {
  cache_dir  <- ecb_cache_dir()
  cache_file <- file.path(cache_dir, "dataflows.rds")

  if (cache && ecb_cache_fresh(cache_file)) {
    return(readRDS(cache_file))
  }

  cli::cli_progress_step("Fetching ECB dataflow list")
  xml <- ecb_perform("https://data-api.ecb.europa.eu/service/dataflow/ECB",
                     what = "The list of dataflows.", accept = "application/xml")
  cli::cli_progress_done()

  out <- parse_dataflows(xml)
  if (cache) ecb_cache_write(function(path) saveRDS(out, path), cache_file)
  out
}

#' Read the dataflows out of the ECB's XML
#'
#' Each `<str:Dataflow id="EXR" ...>` holds its own `<com:Name>`. The name is
#' looked for inside its dataflow, so a dataflow without one gets NA and does
#' not take the next one's.
#' @noRd
parse_dataflows <- function(xml) {
  flows <- regmatches(xml, gregexpr("<([A-Za-z]+:)?Dataflow [^>]*>.*?</([A-Za-z]+:)?Dataflow>",
                                    xml, perl = TRUE))[[1L]]
  if (length(flows) == 0L) {
    cli::cli_abort("The ECB sent no list of dataflows.", class = "readecb_http_error", call = NULL)
  }
  first <- function(pattern, x) {
    m <- regmatches(x, regexec(pattern, x, perl = TRUE))
    vapply(m, function(p) if (length(p) >= 2L) p[length(p)] else NA_character_, "")
  }
  name <- first("<([A-Za-z]+:)?Name(?: [^>]*)?>([^<]*)<", flows)
  for (e in list(c("&lt;", "<"), c("&gt;", ">"), c("&quot;", "\""), c("&apos;", "'"), c("&amp;", "&"))) {
    name <- gsub(e[1L], e[2L], name, fixed = TRUE)
  }
  data.frame(
    dataflow_id = first("^<[^>]*\\sid=\"([^\"]+)\"", flows),
    name        = trimws(name),
    stringsAsFactors = FALSE
  )
}
