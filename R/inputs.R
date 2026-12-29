# Checks of what the user typed. Each stops with a message that names the
# argument and says what is allowed.

check_choice <- function(x, choices, arg, several = FALSE, upper = FALSE) {
  if (!several && identical(x, choices)) return(choices[[1L]])
  hit <- NA
  if (is.character(x) && length(x) > 0L && (several || length(x) == 1L)) {
    ask <- unique(trimws(x))
    hit <- if (upper) match(toupper(ask), choices) else pmatch(ask, choices)
  }
  if (anyNA(hit)) {
    cli::cli_abort(c(
      "{.arg {arg}} must be {if (several) 'one or more' else 'one'} of {.or {.val {choices}}}.",
      "x" = "You gave {.val {x}}."
    ), call = NULL)
  }
  choices[sort(unique(hit))]
}

check_flag <- function(x, arg) {
  if (!isTRUE(x) && !isFALSE(x)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.", call = NULL)
  }
}

# One dataflow or key, for ecb_get().
check_code <- function(x, arg, example) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x) || grepl("[/?#&[:space:]]", x)) {
    cli::cli_abort("{.arg {arg}} must be one code of the ECB, such as {.val {example}}.", call = NULL)
  }
}

check_country <- function(country) {
  if (is.character(country)) country <- unique(toupper(trimws(country)))
  if (!is.character(country) || length(country) == 0L || !all(grepl("^[A-Z][A-Z0-9]{1,2}$", country))) {
    cli::cli_abort("{.arg country} must be one or more codes, such as {.val U2} for the euro area or {.val DE}.",
                   call = NULL)
  }
  sort(country)
}

# The ECB takes a year, quarter, month, half-year, week or day. It reads
# anything else in its own way, so other forms stop here.
check_period <- function(x, arg) {
  if (is.null(x)) return(NULL)
  if (length(x) == 1L && !is.na(x)) {
    if (inherits(x, c("Date", "POSIXt"))) return(format(x, "%Y-%m-%d"))
    x <- trimws(as.character(x))
    if (grepl("^\\d{4}(-(0[1-9]|1[0-2]|Q[1-4]|S[12]|W(0[1-9]|[1-4]\\d|5[0-3])|\\d{2}-\\d{2}))?$", x) &&
        !is.na(period_start(x))) {
      return(x)
    }
  }
  cli::cli_abort(
    "{.arg {arg}} must be one year, quarter, month or day, such as {.val 2024}, {.val 2024-Q1}, {.val 2024-03} or {.val 2024-03-15}.",
    call = NULL
  )
}

# Both ends, checked. `from = "2024-06", to = "2024"` is June to December.
check_range <- function(from, to) {
  from <- check_period(from, "from")
  to   <- check_period(to, "to")
  if (!is.null(from) && !is.null(to) && period_start(from) > period_end(to)) {
    cli::cli_abort("{.arg from} ({from}) must not be after {.arg to} ({to}).", call = NULL)
  }
  list(from = from, to = to)
}

# The first day of each of the ECB's periods: days (2024-01-15), months (2024-01),
# quarters (2024-Q1), half-years (2024-S1), ISO weeks (2024-W01) and years (2024).
# NA for anything else.
period_start <- function(x) {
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

# The range in the periods of the series itself. The ECB sends a month only if all of
# it is in the range, so "2026-03-01", which is how the results write March, would
# leave March out. The first code of a key is the frequency. A key with several, or
# none, is left as it is, and so is a period as long as the series' own or longer.
fit_range <- function(range, key) {
  frequency <- sub("\\..*", "", key)
  days <- c(M = 31, Q = 92, H = 184, S = 184, A = 366)[frequency]
  if (is.na(days)) return(range)
  fit <- function(x, day) {
    if (is.null(x) || period_end(x) - period_start(x) + 1 >= days - 3) return(x)
    year  <- format(day, "%Y")
    month <- as.integer(format(day, "%m"))
    switch(frequency, M = format(day, "%Y-%m"), Q = sprintf("%s-Q%d", year, (month + 2L) %/% 3L),
           A = year, sprintf("%s-S%d", year, (month + 5L) %/% 6L))
  }
  list(from = if (!is.null(range$from)) fit(range$from, period_start(range$from)),
       to   = if (!is.null(range$to)) fit(range$to, period_end(range$to)))
}

period_end <- function(x) {
  unit <- c(Q = "quarter", S = "6 months", W = "week")[substr(x, 6L, 6L)]
  if (is.na(unit)) unit <- c(`4` = "year", `7` = "month", `10` = "day")[[as.character(nchar(x))]]
  seq(period_start(x), by = unit, length.out = 2L)[2L] - 1L
}
