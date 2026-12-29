# The ECB series behind each function.
#
# When the ECB moves a series, change its row here and nothing else. A * in a
# key stands for the country, currency or maturity asked for. `area` and `title`
# are the ECB's own words, which the help pages repeat. test-live.R asks the ECB
# for the title of every row.
ECB_SERIES <- utils::read.table(header = TRUE, sep = "|", strip.white = TRUE, quote = "",
                                colClasses = "character", na.strings = "-", text = "
fn                 | option                | dataflow | key                                                | frequency | unit                 | area                             | title
ecb_policy_rates   | Deposit facility rate | FM       | D.U2.EUR.4F.KR.DFR.LEV                             | daily     | per cent a year      | Euro area (changing composition) | Deposit facility - date of changes (raw data) - Level
ecb_policy_rates   | Main refinancing rate | FM       | D.U2.EUR.4F.KR.MRR_RT.LEV                          | daily     | per cent a year      | Euro area (changing composition) | Main refinancing operations - Minimum bid rate/fixed rate (date of changes) - Level
ecb_policy_rates   | Marginal lending rate | FM       | D.U2.EUR.4F.KR.MLFR.LEV                            | daily     | per cent a year      | Euro area (changing composition) | Marginal lending facility - date of changes (raw data) - Level
ecb_estr           | -                     | EST      | B.EU000A2X2A25.WT                                  | daily     | per cent a year      | -                                | Euro short-term rate
ecb_euribor        | 1M                    | FM       | M.U2.EUR.RT.MM.EURIBOR1MD_.HSTA                    | monthly   | per cent a year      | Euro area (changing composition) | Euribor 1-month - Historical close, average of observations through period
ecb_euribor        | 3M                    | FM       | M.U2.EUR.RT.MM.EURIBOR3MD_.HSTA                    | monthly   | per cent a year      | Euro area (changing composition) | Euribor 3-month - Historical close, average of observations through period
ecb_euribor        | 6M                    | FM       | M.U2.EUR.RT.MM.EURIBOR6MD_.HSTA                    | monthly   | per cent a year      | Euro area (changing composition) | Euribor 6-month - Historical close, average of observations through period
ecb_euribor        | 12M                   | FM       | M.U2.EUR.RT.MM.EURIBOR1YD_.HSTA                    | monthly   | per cent a year      | Euro area (changing composition) | Euribor 1-year - Historical close, average of observations through period
ecb_yield_curve    | -                     | YC       | B.U2.EUR.4F.G_N_A.SV_C_YM.SR_*                     | daily     | per cent a year      | Euro area (changing composition) | AAA yield curve - 10-year spot rate
ecb_mortgage_rates | -                     | MIR      | M.*.B.A2C.AM.R.A.2250.EUR.N                        | monthly   | per cent a year      | Euro area (changing composition) | Cost of borrowing for households for house purchase
ecb_lending_rates  | -                     | MIR      | M.*.B.A2I.AM.R.A.2240.EUR.N                        | monthly   | per cent a year      | Euro area (changing composition) | Cost of borrowing for corporations
ecb_money_supply   | M3                    | BSI      | M.U2.N.V.M30.X.1.U2.2300.Z01.E                     | monthly   | EUR million          | Euro area (changing composition) | Monetary aggregate M3, Stocks
ecb_money_supply   | M2                    | BSI      | M.U2.N.V.M20.X.1.U2.2300.Z01.E                     | monthly   | EUR million          | Euro area (changing composition) | Monetary aggregate M2, Stocks
ecb_money_supply   | M1                    | BSI      | M.U2.N.V.M10.X.1.U2.2300.Z01.E                     | monthly   | EUR million          | Euro area (changing composition) | Monetary aggregate M1, Stocks
ecb_hicp           | annual_rate           | HICP     | M.*.N.000000.4D0.ANR                               | monthly   | per cent             | Euro area (Member States and Institutions of the Euro Area) changing composition | HICP Inflation rate - Total - Annual rate of change
ecb_hicp           | index                 | HICP     | M.*.N.000000.4D0.INX                               | monthly   | index, 2025 = 100    | Euro area (Member States and Institutions of the Euro Area) changing composition | HICP Inflation rate - Total - Index
ecb_exchange_rate  | monthly               | EXR      | M.*.EUR.SP00.A                                     | monthly   | currency per euro    | -                                | US dollar/Euro ECB reference exchange rate
ecb_exchange_rate  | daily                 | EXR      | D.*.EUR.SP00.A                                     | daily     | currency per euro    | -                                | US dollar/Euro ECB reference exchange rate
")

# What a function can be asked for: the options of its rows.
series_options <- function(fn) ECB_SERIES$option[ECB_SERIES$fn == fn]

# Fetch the series of one function. Either several options or several codes (to
# put in place of the *) are asked for at once, and `label` is the column that
# says which row is which. Without a label there is one series.
ecb_series <- function(fn, option = NA, code = "", label = NULL, from = NULL, to = NULL, cache = TRUE) {
  rows  <- ECB_SERIES[ECB_SERIES$fn == fn & ECB_SERIES$option %in% option, ]
  flow  <- rows$dataflow[[1L]]
  keys  <- rows$key
  asked <- rows$option
  if (grepl("*", keys[[1L]], fixed = TRUE)) {
    keys  <- vapply(code, function(x) sub("*", x, keys, fixed = TRUE), "", USE.NAMES = FALSE)
    asked <- code
  }
  df  <- ecb_data(flow, join_keys(keys), from, to, cache, what = if (!is.null(label)) {
    cli::format_inline("the {label}{cli::qty(length(asked))}{?/s} {.val {asked}}")
  }, known = paste0(flow, ".", keys))
  got <- match(df$KEY, paste0(flow, ".", keys))
  out <- data.frame(date = df$TIME_PERIOD, stringsAsFactors = FALSE)
  if (!is.null(label)) out[[label]] <- as.character(asked[got])
  out$value <- df$OBS_VALUE
  # The ECB sends empty rows for months before a series starts.
  keep <- !is.na(out$value)
  out  <- out[keep, , drop = FALSE][order(got[keep], out$date[keep]), , drop = FALSE]
  rownames(out) <- NULL
  if (nrow(df) > 0L && !is.null(label)) warn_missing(asked, out[[label]], label)
  out
}

# Several keys as one: the parts that differ are joined with a +.
join_keys <- function(keys) {
  parts <- do.call(rbind, strsplit(keys, ".", fixed = TRUE))
  paste(apply(parts, 2L, function(x) paste(unique(x), collapse = "+")), collapse = ".")
}

warn_missing <- function(asked, got, label) {
  none <- setdiff(asked, got)
  if (length(none) > 0L) {
    cli::cli_warn(c(
      "The ECB has nothing for the {label}{cli::qty(length(none))}{?/s} {.val {none}} in this range.",
      "i" = "Check the code{cli::qty(length(none))}{?/s} and the dates."
    ), call = NULL)
  }
}

# Used in the help pages: the ECB's own names for the series of a function.
series_help <- function(fn) {
  x    <- ECB_SERIES[ECB_SERIES$fn == fn, ]
  key  <- paste0(x$dataflow, ".", x$key)
  star <- c(ecb_yield_curve = "10Y", ecb_exchange_rate = "USD")
  code <- if (fn %in% names(star)) star[[fn]] else "U2"
  page <- sub("*", code, key, fixed = TRUE)
  paste0("* [", page, "](https://data.ecb.europa.eu/data/datasets/", x$dataflow, "/", page, "): \"", x$title, "\"",
         collapse = "\n")
}
