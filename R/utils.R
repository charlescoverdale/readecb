# Internal helpers for readecb

ecb_base_url <- "https://data-api.ecb.europa.eu/service/data/"

#' Get the cache directory, respecting the readecb.cache_dir option
#' @noRd
ecb_cache_dir <- function() {
  getOption("readecb.cache_dir", default = tools::R_user_dir("readecb", "cache"))
}

#' Cache lifetime in hours, respecting the readecb.cache_ttl option
#'
#' ECB series are revised and extended continually, so a cached response
#' older than this is fetched again. The default is 24 hours.
#' @noRd
ecb_cache_ttl <- function() {
  ttl <- getOption("readecb.cache_ttl", default = 24)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort("Option {.code readecb.cache_ttl} must be a single non-negative number of hours.")
  }
  ttl
}

#' TRUE if a cache file exists and is younger than the cache lifetime
#' @noRd
ecb_cache_fresh <- function(path) {
  if (!file.exists(path)) return(FALSE)
  age <- difftime(Sys.time(), file.info(path)$mtime, units = "hours")
  as.numeric(age) < ecb_cache_ttl()
}

#' Build a request to the ECB Data Portal with stall protection
#'
#' httr2 sets no transfer timeout, so a server that accepts the connection
#' and then stops sending would hang the session indefinitely (seen on
#' 2026-11-17, when the EURIBOR request hung for over 10 minutes). These
#' options abort a connection that takes over 20 seconds to open, or a
#' transfer that moves under 1 byte per second for 60 seconds, while
#' letting a slow but progressing download finish. Set the
#' `readecb.timeout` option to a number of seconds for a hard cap on the
#' whole request as well.
#' @param url Character. The full request URL.
#' @return An httr2 request.
#' @noRd
ecb_request <- function(url) {
  req <- httr2::request(url)
  req <- httr2::req_options(
    req,
    connecttimeout = 20L,
    low_speed_limit = 1L,
    low_speed_time = 60L
  )
  timeout <- getOption("readecb.timeout", default = NULL)
  if (!is.null(timeout)) {
    if (!is.numeric(timeout) || length(timeout) != 1L || is.na(timeout) ||
        timeout <= 0) {
      cli::cli_abort("Option {.code readecb.timeout} must be a single positive number of seconds.")
    }
    req <- httr2::req_timeout(req, timeout)
  }
  req
}

#' Send a request to the ECB and return the text of the reply
#'
#' The one path for every download in the package. The ECB sends a 404 for an
#' unknown dataflow or key, and `no_data` is called then.
#' @noRd
ecb_perform <- function(url, what, no_data = NULL, accept = NULL) {
  req <- ecb_request(url)
  if (!is.null(accept)) req <- httr2::req_headers(req, Accept = accept)
  # Five requests in ten seconds. `rate =` alone would let the first 30 go at
  # once, and the ECB then refuses the connection for some minutes.
  req <- httr2::req_throttle(req, capacity = 5, fill_time_s = 10)
  req <- httr2::req_retry(
    req, max_tries = 4L, backoff = ~ 8, max_seconds = 20,
    # The ECB answers 400 with a web page when it limits a connection. A bad
    # key is a 404, so a 400 of that kind is worth another try.
    is_transient = function(resp) {
      status <- httr2::resp_status(resp)
      busy <- status == 429L || status >= 500L || (status == 400L && is_web_page(resp))
      # httr2 sleeps for as long as the server asks, whatever `max_seconds`
      # says. Report a long wait and let the user choose.
      wait <- httr2::resp_retry_after(resp)
      busy && (is.na(wait) || wait <= 20)
    }
  )
  req <- httr2::req_error(req, is_error = function(resp) FALSE)

  resp <- tryCatch(
    httr2::req_perform(req),
    error = function(e) {
      cli::cli_abort(c(
        "Failed to connect to the ECB Data Portal API.",
        "i" = "The ECB's service may be busy, or your connection may be down. Try again later.",
        "x" = "{conditionMessage(e)}"
      ), class = "readecb_offline_error", call = NULL)
    }
  )

  status <- httr2::resp_status(resp)
  if (status == 404L && !is.null(no_data)) no_data()
  if (is_web_page(resp) && status == 400L) {
    cli::cli_abort(c(
      "The ECB Data Portal is rate-limiting this connection.",
      "i" = "The query is almost certainly fine: an unknown dataflow or key returns a 404, not this.",
      "i" = "Wait a little before trying again, or space out repeated calls.",
      "i" = "{what}"
    ), class = "readecb_http_error", call = NULL)
  }
  if (is_web_page(resp)) {
    cli::cli_abort(c(
      "The ECB Data Portal returned a web page rather than data (HTTP {status}).",
      "i" = "The service is probably unavailable or under maintenance. Try again later.",
      "i" = "{what}"
    ), class = "readecb_http_error", call = NULL)
  }
  text <- if (httr2::resp_has_body(resp)) httr2::resp_body_string(resp) else ""
  if (status >= 400L) {
    # The ECB says what is wrong with a query, such as a key with too few parts.
    reason <- regmatches(text, regexec("\"detail\"\\s*:\\s*\"([^\"]*)\"", text))[[1L]][2L]
    cli::cli_abort(c("The ECB Data Portal refused the request (HTTP {status}).",
                     if (!is.na(reason)) c("x" = "The ECB says: {reason}"), "i" = "{what}"),
                   class = "readecb_http_error", call = NULL)
  }
  text
}

#' @noRd
is_web_page <- function(resp) {
  type <- httr2::resp_content_type(resp)
  !is.na(type) && grepl("text/html", type, fixed = TRUE)
}

#' Fetch data from the ECB Data Portal API
#'
#' @param dataflow Character. The dataflow identifier (e.g. "EXR", "FM").
#' @param key Character. The SDMX series key.
#' @param from,to Optional start and end dates (see `ecb_period()`).
#' @param cache Logical. If `TRUE` (the default), cache the downloaded file
#'   locally and reuse it until it is older than `ecb_cache_ttl()` hours.
#' @return A data frame with the columns of the CSV reply. Every column is
#'   text except `OBS_VALUE`: a code such as "000000" or "F" must not become
#'   0 or FALSE.
#' @noRd
ecb_fetch <- function(dataflow, key, from = NULL, to = NULL, cache = TRUE) {
  for (x in list(dataflow, key)) {
    if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x) || grepl("[?#[:space:]]", x)) {
      cli::cli_abort("The dataflow and the key must each be one ECB code, e.g. {.val EXR} and {.val M.USD.EUR.SP00.A}.",
                     call = NULL)
    }
  }
  from <- ecb_period(from, "from")
  to   <- ecb_period(to, "to")
  url  <- paste0(
    ecb_base_url, dataflow, "/", key, "?format=csvdata&detail=dataonly",
    if (!is.null(from)) paste0("&startPeriod=", from),
    if (!is.null(to))   paste0("&endPeriod=", to)
  )

  cache_file <- file.path(ecb_cache_dir(), ecb_cache_name(dataflow, url))
  if (cache && ecb_cache_fresh(cache_file)) {
    return(ecb_parse(readLines(cache_file, warn = FALSE, encoding = "UTF-8")))
  }

  dates <- paste0(if (!is.null(from)) paste(" from", from),
                  if (!is.null(to)) paste(" to", to))
  no_data <- function() {
    cli::cli_abort(c(
      "The ECB has no data for {.val {key}} in dataflow {.val {dataflow}}{dates}.",
      "i" = "Check the key and the dates. {.fn list_ecb_dataflows} lists the dataflows."
    ), class = "readecb_no_data", call = NULL)
  }

  text <- ecb_perform(url, what = paste0("Dataflow ", dataflow, ", key ", key),
                      no_data = no_data)
  lines <- strsplit(text, "\r?\n")[[1L]]
  # A range with no data in it is an empty reply with a normal status.
  if (sum(nzchar(lines)) < 2L) no_data()
  if (!grepl("^\"?KEY\"?,", lines[[1L]])) {
    cli::cli_abort(c("The ECB sent something other than data.", "x" = "{substr(lines[[1L]], 1L, 100L)}"),
                   class = "readecb_http_error", call = NULL)
  }
  df <- ecb_parse(lines)
  if (cache) ecb_cache_write(function(path) writeLines(lines, path, useBytes = TRUE), cache_file)
  df
}

#' Read the ECB's CSV, leaving codes as they are
#' @noRd
ecb_parse <- function(lines) {
  df <- utils::read.csv(text = lines, stringsAsFactors = FALSE, check.names = FALSE,
                        colClasses = "character", na.strings = "", encoding = "UTF-8")
  df$OBS_VALUE <- suppressWarnings(as.numeric(df$OBS_VALUE))
  df
}

#' Write a cache file beside its final place, then move it there
#'
#' A failed or interrupted write never leaves half a file, or destroys a good
#' copy.
#' @noRd
ecb_cache_write <- function(write, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  part <- tempfile("part_", tmpdir = dirname(path))
  on.exit(unlink(part))
  ok <- tryCatch(suppressWarnings({
    write(part)
    file.rename(part, path)
  }), error = function(e) FALSE)
  if (!ok) cli::cli_warn("Could not save the download in {.path {dirname(path)}}. The data are returned as usual.")
}

#' Cache file name: the dataflow and the MD5 of the whole address
#' @noRd
ecb_cache_name <- function(dataflow, url) {
  tmp <- tempfile()
  on.exit(unlink(tmp))
  writeBin(charToRaw(enc2utf8(url)), tmp)
  paste0(gsub("[^A-Za-z0-9]", "_", dataflow), "_", unname(tools::md5sum(tmp)), ".csv")
}

#' Check a start or end date
#'
#' The ECB takes a year, month, quarter, half-year, week or day. It reads
#' anything else in its own way or ignores it, so other forms stop here.
#' @noRd
ecb_period <- function(x, arg) {
  if (is.null(x)) return(NULL)
  if (length(x) == 1L && !is.na(x)) {
    if (inherits(x, c("Date", "POSIXt"))) return(format(x, "%Y-%m-%d"))
    x <- trimws(as.character(x))
    if (grepl("^\\d{4}(-(0[1-9]|1[0-2]|Q[1-4]|S[12]|W(0[1-9]|[1-4]\\d|5[0-3])))?$", x)) return(x)
    if (grepl("^\\d{4}-\\d{2}-\\d{2}$", x) && !is.na(as.Date(x, format = "%Y-%m-%d"))) return(x)
  }
  cli::cli_abort(
    "{.arg {arg}} must be one year, quarter, month or day, such as {.val 2024}, {.val 2024-Q1}, {.val 2024-03} or {.val 2024-03-15}.",
    call = NULL
  )
}

#' Check country codes: upper case, each once
#' @noRd
ecb_countries <- function(country) {
  if (is.character(country)) country <- unique(toupper(trimws(country)))
  if (!is.character(country) || length(country) == 0L || !all(grepl("^[A-Z][A-Z0-9]{1,2}$", country))) {
    cli::cli_abort("{.arg country} must be one or more codes, such as {.val U2} for the euro area or {.val DE}.",
                   call = NULL)
  }
  country
}

#' The columns every named function returns, in order of `label` and date
#'
#' `label` is a list of one named vector, such as the country of each row, or
#' NULL. `levels` gives the order of its values.
#' @noRd
ecb_tidy <- function(df, label = NULL, levels = NULL) {
  out <- data.frame(date = parse_ecb_date(df$TIME_PERIOD), stringsAsFactors = FALSE)
  if (!is.null(label)) out[[names(label)]] <- unname(label[[1L]])
  out$value <- df$OBS_VALUE
  rank <- if (is.null(label)) 0L else match(label[[1L]], levels)
  out <- out[order(rep_len(rank, nrow(out)), out$date), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Tell the user which of several codes came back with nothing
#' @noRd
ecb_warn_missing <- function(asked, got, what) {
  none <- setdiff(asked, got)
  if (length(none) > 0L) {
    cli::cli_warn("The ECB has no data for the {what}{cli::qty(none)}{?/s} {.val {none}} in this range.",
                  call = NULL)
  }
}

#' Turn ECB TIME_PERIOD values into the first day of each period
#'
#' Days (`2024-01-15`), months (`2024-01`), quarters (`2024-Q1`), half-years
#' (`2024-S1`), ISO weeks (`2024-W01`, from Monday) and years (`2024`).
#'
#' @param x Character vector of TIME_PERIOD values.
#' @return A Date vector.
#' @noRd
parse_ecb_date <- function(x) {
  x   <- as.character(x)
  iso <- rep(NA_character_, length(x))
  yr  <- substr(x, 1L, 4L)
  is  <- function(pattern) !is.na(x) & grepl(pattern, x)

  i <- is("^\\d{4}-\\d{2}-\\d{2}$")
  iso[i] <- x[i]
  i <- is("^\\d{4}-\\d{2}$")
  iso[i] <- paste0(x[i], "-01")
  i <- is("^\\d{4}-Q[1-4]$")
  iso[i] <- sprintf("%s-%02d-01", yr[i], 3L * as.integer(substr(x[i], 7L, 7L)) - 2L)
  i <- is("^\\d{4}-S[12]$")
  iso[i] <- sprintf("%s-%02d-01", yr[i], 6L * as.integer(substr(x[i], 7L, 7L)) - 5L)
  i <- is("^\\d{4}$")
  iso[i] <- paste0(x[i], "-01-01")
  out <- as.Date(iso, format = "%Y-%m-%d")

  # ISO week 1 is the week with 4 January in it. Weeks start on Monday.
  i <- is("^\\d{4}-W\\d{2}$")
  fourth <- as.Date(paste0(yr[i], "-01-04"), format = "%Y-%m-%d")
  monday <- fourth - (as.integer(format(fourth, "%u")) - 1L)
  out[i] <- monday + 7L * (as.integer(substr(x[i], 7L, 8L)) - 1L)
  out
}
