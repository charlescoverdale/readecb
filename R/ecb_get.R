#' Any series of the European Central Bank, by its key
#'
#' [list_ecb_dataflows()] lists the ECB's datasets, which it calls dataflows. The
#' key of every series is on its page at <https://data.ecb.europa.eu>. It has one
#' code for each dimension, separated by dots. Join several codes with `+`, or
#' leave a place empty for all of them: `"M..EUR.SP00.A"` is every currency.
#'
#' The first code is the frequency, such as `M` for monthly or `W` for weekly. Ask for one
#' at a time if you give a range: with several, the ECB leaves out a period that is only
#' partly in the range. A week counts as part of the month or year that its Monday is in.
#'
#' @param dataflow The dataflow, such as `"EXR"`.
#' @param key The key without the dataflow in front, such as
#'   `"M.USD.EUR.SP00.A"`.
#' @param from,to First and last period: a year (`"2024"`), quarter (`"2024-Q1"`),
#'   month (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`. Both ends are
#'   included: for a monthly series, a day stands for the month it is in, and the same
#'   goes for weeks, quarters, half-years and years. The default, `NULL`, is everything
#'   there is.
#' @param cache Use a copy saved in the last 24 hours, if there is one? `FALSE`
#'   downloads again and saves nothing.
#'
#' @return A data frame with one row for each observation and the ECB's own
#'   columns. `TIME_PERIOD` is a `Date`, the first day of the period, and
#'   `OBS_VALUE` a number, `NA` where the ECB gives none. The rest are codes, as
#'   text. If the ECB has nothing in the range, the table is empty, there is a
#'   warning, and the columns are `KEY`, `TIME_PERIOD` and `OBS_VALUE`.
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' # M3 adjusted for the season, as in the ECB's press releases
#' try(ecb_get("BSI", "M.U2.Y.V.M30.X.1.U2.2300.Z01.E", from = "2024"))
#' options(op)
#' }
ecb_get <- function(dataflow, key, from = NULL, to = NULL, cache = TRUE) {
  check_code(dataflow, "dataflow", "EXR")
  check_code(key, "key", "M.USD.EUR.SP00.A")
  ecb_data(dataflow, key, from, to, cache)
}


#' The datasets of the European Central Bank
#'
#' The ECB calls them dataflows. Use the code in [ecb_get()], or put it after
#' `https://data.ecb.europa.eu/data/datasets/` to see the series in it.
#'
#' @inheritParams ecb_get
#'
#' @return A data frame with one row for each dataflow, and the columns
#'   `dataflow_id` (its code) and `name` (`NA` if the ECB gives none).
#'
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = tempdir())
#' try({
#'   flows <- list_ecb_dataflows()
#'   flows[grepl("bank", flows$name, ignore.case = TRUE), ]
#' })
#' options(op)
#' }
list_ecb_dataflows <- function(cache = TRUE) {
  check_flag(cache, "cache")
  pattern <- "<([A-Za-z]+:)?Dataflow [^>]*>.*?</([A-Za-z]+:)?Dataflow>"
  lines <- ecb_download(paste0(ECB_API, "dataflow/ECB"), "dataflows.xml", cache, check = function(x) {
    if (!grepl(pattern, paste(x, collapse = " "), perl = TRUE)) {
      no_reply("the reply is not a list of dataflows", paste("Please report it at", ECB_ISSUES))
    }
  }, unknown = list(reason = "the list of dataflows is not there any more (HTTP 404)",
                    advice = paste("Please report it at", ECB_ISSUES)))
  if (!any(nzchar(lines))) layout_error("The list of dataflows is empty.")
  xml   <- paste(lines, collapse = " ")
  flows <- regmatches(xml, gregexpr(pattern, xml, perl = TRUE))[[1L]]

  # The name is looked for inside its own dataflow, so one without a name does
  # not take the next one's.
  first <- function(pattern) {
    found <- regmatches(flows, regexec(pattern, flows, perl = TRUE))
    vapply(found, function(x) if (length(x) > 0L) x[length(x)] else NA_character_, "")
  }
  name <- first("<([A-Za-z]+:)?Name(?: [^>]*)?>([^<]*)<")
  for (x in list(c("&lt;", "<"), c("&gt;", ">"), c("&quot;", "\""), c("&apos;", "'"), c("&amp;", "&"))) {
    name <- gsub(x[1L], x[2L], name, fixed = TRUE)
  }
  data.frame(dataflow_id = first("^<[^>]*\\sid=\"([^\"]+)\""), name = trimws(name), stringsAsFactors = FALSE)
}
