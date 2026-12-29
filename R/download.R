# Everything that asks the ECB for something, saves the reply or reads it.

ECB_API    <- "https://data-api.ecb.europa.eu/service/"
ECB_ISSUES <- "https://github.com/charlescoverdale/readecb/issues"

ecb_cache_dir <- function() {
  getOption("readecb.cache_dir", default = tools::R_user_dir("readecb", "cache"))
}

# Hours for which a saved copy is used again.
ecb_cache_ttl <- function() {
  ttl <- getOption("readecb.cache_ttl", default = 24)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort("The option {.code readecb.cache_ttl} must be a single number of hours, zero or more.", call = NULL)
  }
  ttl
}

# Fetch `url` and return the lines of the reply.
#
# `file` is the name of the saved copy. `check` looks at a new reply and stops if
# it is not what was expected, so a bad reply is never saved. If there is no new
# reply that can be read, an old copy is used with a warning. An empty reply is an answer (nothing
# in this range), and is not saved.
ecb_download <- function(url, file, cache, check, unknown) {
  path  <- file.path(ecb_cache_dir(), file)
  saved <- file.exists(path)
  day   <- if (saved) format(file.mtime(path), "%Y-%m-%d")
  if (cache && saved && difftime(Sys.time(), file.mtime(path), units = "hours") < ecb_cache_ttl()) {
    cli::cli_inform("Using the copy saved on {day}.")
    return(readLines(path, warn = FALSE, encoding = "UTF-8"))
  }

  cli::cli_inform("Downloading from the European Central Bank.")
  lines <- tryCatch({
    x <- ecb_request(url, unknown)
    if (any(nzchar(x))) check(x)
    x
  }, readecb_no_reply = identity, readecb_layout_error = identity)
  if (is.character(lines)) {
    if (cache && any(nzchar(lines))) save_copy(lines, path)
    return(lines)
  }

  reason <- lines$problem %||% conditionMessage(lines)
  if (cache && saved) {
    cli::cli_warn(c(
      "No new data from the European Central Bank, so this is the copy saved on {day}.",
      "x" = "{reason}", "i" = "Address: {.url {url}}"
    ), call = NULL)
    return(readLines(path, warn = FALSE, encoding = "UTF-8"))
  }
  if (inherits(lines, "readecb_layout_error")) rlang::cnd_signal(lines)
  cli::cli_abort(c(
    "Could not get this from the European Central Bank: {.url {url}}",
    "x" = "{reason}", "i" = "{lines$advice}",
    "i" = if (saved) "There is a copy saved on {day}: use it with {.code cache = TRUE}."
  ), class = "readecb_no_reply", call = NULL)
}

# Stop inside ecb_download(), with the reason and what to do about it.
no_reply <- function(reason, advice, .envir = parent.frame()) {
  rlang::abort(cli::format_inline(reason, .envir = .envir), advice = advice,
               class = "readecb_no_reply", call = NULL)
}

# One request: five may go out at once, and after that one every two seconds.
# Three tries, with no wait of over 20 seconds between them. It gives up if there is no connection in 20 seconds, or
# if nothing arrives for a minute.
ecb_request <- function(url, unknown) {
  resp <- tryCatch(
    httr2::request(url) |>
      httr2::req_user_agent("readecb R package") |>
      httr2::req_throttle(capacity = 5, fill_time_s = 10) |>
      httr2::req_options(connecttimeout = 20L, low_speed_limit = 1L, low_speed_time = 60L) |>
      httr2::req_retry(max_tries = 3, retry_on_failure = TRUE, backoff = function(i) i,
                       is_transient = worth_a_wait) |>
      httr2::req_error(is_error = function(resp) FALSE) |>
      httr2::req_perform(),
    error = function(e) {
      cause <- conditionMessage(if (is.null(e$parent)) e else e$parent)
      no_reply("the website could not be reached ({cause})",
               "Check your internet connection, or try again later.")
    }
  )
  status <- httr2::resp_status(resp)
  if (status == 429L || (status == 400L && is_web_page(resp))) {
    no_reply("the ECB is limiting requests from this connection (HTTP {status})",
             "Wait a few minutes. There is nothing wrong with what you asked for.")
  }
  if (is_web_page(resp)) {
    no_reply("the ECB sent a web page in place of data (HTTP {status})", "It is probably busy. Try again later.")
  }
  text <- if (httr2::resp_has_body(resp)) httr2::resp_body_string(resp, encoding = "UTF-8") else ""
  if (status == 404L) no_reply("{unknown$reason}", unknown$advice)
  if (status >= 400L) {
    # The ECB says what is wrong with a key, such as too few parts.
    detail <- regmatches(text, regexec("\"detail\"\\s*:\\s*\"([^\"]*)\"", text))[[1L]][2L]
    if (is.na(detail)) no_reply("the ECB answered with an error (HTTP {status})", "Try again later.")
    no_reply("the ECB refused the request (HTTP {status}): {detail}", "Check the key.")
  }
  if (nzchar(text)) strsplit(text, "\r?\n")[[1L]] else character()
}

# A 400 with a web page is how the ECB limits a connection. A 400 with JSON is a
# bad key. httr2 sleeps for as long as a server asks, which can be an hour.
worth_a_wait <- function(resp) {
  status <- httr2::resp_status(resp)
  wait   <- httr2::resp_retry_after(resp)
  (status == 429L || status >= 500L || (status == 400L && is_web_page(resp))) && (is.na(wait) || wait <= 20)
}

is_web_page <- function(resp) {
  grepl("text/html", httr2::resp_content_type(resp), fixed = TRUE) %in% TRUE
}

# Write beside the final place and then move, so that half a file is never left.
save_copy <- function(lines, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  part <- paste0(path, ".part")
  on.exit(unlink(part))
  ok <- tryCatch(suppressWarnings({
    writeLines(lines, part, useBytes = TRUE)
    file.rename(part, path)
  }), error = function(e) FALSE)
  if (!ok) {
    cli::cli_warn(c(
      "Could not save the download in {.path {dirname(path)}}. The data are returned as usual.",
      "i" = "Choose another folder with {.code options(readecb.cache_dir = )}."
    ), call = NULL)
  }
}

# The name of a saved copy: the dataflow and the MD5 of the whole address, so two
# requests never share one.
copy_name <- function(dataflow, url) {
  tmp <- tempfile()
  on.exit(unlink(tmp))
  writeBin(charToRaw(enc2utf8(url)), tmp)
  paste0(gsub("[^A-Za-z0-9]", "_", dataflow), "_", unname(tools::md5sum(tmp)), ".csv")
}

# The one message for a reply that is not laid out as expected.
layout_error <- function(problem, .envir = parent.frame()) {
  problem <- cli::format_inline(problem, .envir = .envir)
  cli::cli_abort(c(
    "The European Central Bank has changed the layout of its data, and readecb cannot read it.",
    "x" = "{problem}", "i" = "Please report it at {.url {ECB_ISSUES}}."
  ), class = "readecb_layout_error", problem = problem, call = NULL)
}

# Series by key, as the ECB sends them: codes stay text ("000000", "F"),
# TIME_PERIOD is the first day of each period and OBS_VALUE a number. With nothing
# in the range the table is empty and there is a warning. `what` names what the
# user asked for, for the message when the ECB does not know it, and `known` the
# only keys that the reply may have in it.
ecb_data <- function(dataflow, key, from = NULL, to = NULL, cache = TRUE, what = NULL, known = NULL) {
  check_flag(cache, "cache")
  range <- fit_range(check_range(from, to), key)
  dates <- paste0(if (!is.null(range$from)) paste(" from", range$from),
                  if (!is.null(range$to)) paste(" to", range$to))
  url <- paste0(ECB_API, "data/", dataflow, "/", key, "?format=csvdata&detail=dataonly",
                if (!is.null(range$from)) paste0("&startPeriod=", range$from),
                if (!is.null(range$to)) paste0("&endPeriod=", range$to))
  df    <- NULL
  lines <- ecb_download(url, copy_name(dataflow, url), cache, check = function(x) {
    if (!grepl("^\"?KEY\"?,", x[[1L]])) {
      no_reply("the ECB sent something other than data: {.val {substr(x[[1L]], 1L, 60L)}}",
               paste("Try again later. If it goes on, please report it at", ECB_ISSUES))
    }
    if (sum(nzchar(x)) > 1L) df <<- read_series(x, known)
  }, unknown = list(
    reason = if (is.null(what)) {
      cli::format_inline("the ECB has no series {.val {key}} in the dataflow {.val {dataflow}} (HTTP 404)")
    } else {
      paste("the ECB has no series for", what, "(HTTP 404)")
    },
    advice = if (is.null(what)) "Check the key. list_ecb_dataflows() lists the dataflows." else "Check the code."
  ))

  if (sum(nzchar(lines)) < 2L) {
    cli::cli_warn("The ECB has nothing{dates} for {what %||% 'this key'}, so the table is empty.", call = NULL)
    return(data.frame(KEY = character(), TIME_PERIOD = as.Date(character()), OBS_VALUE = numeric()))
  }
  if (is.null(df)) read_series(lines, known) else df
}

# The rows of a reply, checked.
read_series <- function(lines, known = NULL) {
  df <- utils::read.csv(text = lines, check.names = FALSE, colClasses = "character",
                        na.strings = "", encoding = "UTF-8")
  gone <- setdiff(c("KEY", "TIME_PERIOD", "OBS_VALUE"), names(df))
  if (length(gone) > 0L) layout_error("It has no column named {.val {gone}}.")
  odd <- if (!is.null(known)) setdiff(df$KEY, known)
  if (length(odd) > 0L) layout_error("It sent {.val {odd[1L]}}, which was not asked for.")
  value <- suppressWarnings(as.numeric(df$OBS_VALUE))
  odd   <- unique(df$OBS_VALUE[is.na(value) & !df$OBS_VALUE %in% c(NA, "NaN")])
  if (length(odd) > 0L) layout_error("It has text where a number should be: {.val {odd}}.")
  day <- period_start(df$TIME_PERIOD)
  odd <- unique(df$TIME_PERIOD[is.na(day)])
  if (length(odd) > 0L) layout_error("It has a date that cannot be read: {.val {odd}}.")
  df$OBS_VALUE   <- value
  df$TIME_PERIOD <- day
  df
}


#' Delete the saved copies of ECB data
#'
#' Downloads are saved in `tools::R_user_dir("readecb", "cache")`, or in the
#' folder set with `options(readecb.cache_dir = )`, and used again for 24 hours.
#' `options(readecb.cache_ttl = )` changes the number of hours. In a folder of
#' your own, only files that readecb saved are deleted.
#'
#' @return The number of files deleted, invisibly.
#'
#' @examples
#' op <- options(readecb.cache_dir = file.path(tempdir(), "readecb"))
#' clear_cache()
#' options(op)
#' @export
clear_cache <- function() {
  dir   <- ecb_cache_dir()
  files <- list.files(dir, full.names = TRUE)
  files <- files[!dir.exists(files)]
  if (!is.null(getOption("readecb.cache_dir"))) {
    # Names given by this version, and by those up to 0.1.5. A user might choose
    # a name like the older ones, so the first line of the file decides.
    files <- files[grepl("^(dataflows\\.(rds|xml)|[A-Za-z0-9_]+_.+\\.csv)(\\.part)?$", basename(files))]
    ours  <- vapply(files, function(f) {
      grepl("^dataflows", basename(f)) || any(grepl("^\"?KEY\"?,", readLines(f, n = 1L, warn = FALSE)))
    }, NA)
    files <- files[ours]
  }
  unlink(files)
  cli::cli_inform("Deleted {length(files)} saved file{?s} from {.path {dir}}.")
  invisible(length(files))
}
