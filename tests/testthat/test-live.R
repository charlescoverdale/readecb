# The ECB's website itself: do the keys still work, and are they the right series?
# Run with LIVE_CHECKS=true. GitHub does so every week. The figures are those the
# ECB gave on 28 December 2026.

live <- function() skip_if(Sys.getenv("LIVE_CHECKS") != "true", "LIVE_CHECKS is not true")
days_old <- function(x) as.numeric(Sys.Date() - max(x$date))
recent <- function(days) format(Sys.Date() - days, "%Y-%m")

test_that("every key in the table has the title and the area that the help gives", {
  live()
  for (i in seq_len(nrow(ECB_SERIES))) {
    row <- ECB_SERIES[i, ]
    star <- c(ecb_yield_curve = "10Y", ecb_exchange_rate = "USD")[row$fn]
    key <- sub("*", if (is.na(star)) "U2" else star, row$key, fixed = TRUE)
    url <- paste0(ECB_API, "data/", row$dataflow, "/", key, "?format=csvdata&lastNObservations=1")
    x   <- utils::read.csv(text = ecb_request(url, list(reason = "HTTP 404", advice = "")), colClasses = "character")
    expect_equal(x$TITLE, row$title, label = key)
    if (!is.na(row$area)) expect_match(x$TITLE_COMPL, row$area, fixed = TRUE, label = key)
  }
})

test_that("interest rates: published figures, and still up to date", {
  live()
  local_cache()
  x <- quiet(ecb_policy_rates("2008-10-08", "2008-10-15"))
  on <- function(date, rate) x$value[x$date == day(date) & x$rate == rate]
  expect_equal(on("2008-10-09", "Deposit facility rate"), 3.25)
  expect_equal(on("2008-10-09", "Marginal lending rate"), 4.25)
  expect_equal(on("2008-10-15", "Main refinancing rate"), 3.75)
  expect_lt(days_old(quiet(ecb_policy_rates(recent(40)))), 7)
  expect_equal(quiet(ecb_estr(to = "2019-10-01")), data.frame(date = day("2019-10-01"), value = -0.549))
  expect_lt(days_old(quiet(ecb_estr(recent(40)))), 10)
  x <- quiet(ecb_euribor(c("1M", "3M", "6M", "12M"), from = recent(120)))
  expect_setequal(x$tenor, c("1M", "3M", "6M", "12M"))
  expect_lt(days_old(x), 75)
  x <- quiet(ecb_yield_curve(c("3M", "1Y6M", "10Y"), from = recent(40)))
  expect_lt(days_old(x), 14)
  expect_equal(quiet(ecb_yield_curve("10Y", "2024-01-02", "2024-01-02"))$value, 2.12, tolerance = 0.005)
})

test_that("borrowing: the ECB's press release for December 2024, and still up to date", {
  live()
  local_cache()
  # 4 February 2025: companies 4.36 per cent, house purchase 3.39. Small revisions follow.
  expect_equal(quiet(ecb_lending_rates(from = "2024-12", to = "2024-12"))$value, 4.36, tolerance = 0.01)
  expect_equal(quiet(ecb_mortgage_rates(from = "2024-12", to = "2024-12"))$value, 3.39, tolerance = 0.01)
  for (f in list(ecb_lending_rates, ecb_mortgage_rates)) {
    x <- expect_no_warning(quiet(f(c("U2", "DE", "BG"), from = recent(150))))
    expect_lt(days_old(x), 110)
  }
  x <- quiet(ecb_money_supply("M3", from = recent(150)))
  expect_lt(days_old(x), 110)
  expect_equal(quiet(ecb_money_supply("M3", "2020-12", "2020-12"))$value, 14503587, tolerance = 0.02)
})

test_that("inflation: the peak of October 2022, Eurostat's monthly rate, and still up to date", {
  live()
  local_cache()
  x <- quiet(ecb_hicp(from = "2022", to = "2023"))
  expect_equal(max(x$value), 10.6)
  expect_equal(x$date[which.max(x$value)], day("2022-10-01"))
  expect_equal(mean(quiet(ecb_hicp(measure = "index", from = "2025", to = "2025"))$value), 100, tolerance = 1e-4)
  expect_equal(quiet(ecb_hicp("DE", "monthly_rate", "2025-07", "2025-07"))$value, 0.4)
  expect_lt(days_old(quiet(ecb_hicp(from = recent(120)))), 75)
})

test_that("exchange rates: a day, a fixed rate, and the list of currencies", {
  live()
  local_cache()
  expect_equal(quiet(ecb_exchange_rate("USD", "daily", "2024-01-02", "2024-01-02"))$value, 1.0956)
  expect_lt(days_old(quiet(ecb_exchange_rate("USD", "daily", recent(40)))), 10)
  # The lev was fixed at 1.95583, and ended when Bulgaria joined.
  x <- quiet(ecb_exchange_rate("BGN", from = "2025-06"))
  expect_equal(unique(x$value), 1.9558)
  expect_equal(max(x$date), day("2025-12-01"))
  all <- quiet(ecb_get("EXR", "M..EUR.SP00.A"))
  last <- tapply(format(all$TIME_PERIOD), all$CURRENCY, max)
  expect_setequal(names(last), c(names(CURRENCIES), names(OLD_CURRENCIES)))
  now <- last == max(last)
  expect_setequal(names(last)[now], names(CURRENCIES))
  old <- last[names(OLD_CURRENCIES)]
  expect_equal(paste(month.name[as.integer(substr(old, 6, 7))], substr(old, 1, 4)), sub("^.*, ", "", unname(OLD_CURRENCIES)))
})

test_that("the list of dataflows has names, and a bad key gets the ECB's reason", {
  live()
  local_cache()
  x <- quiet(list_ecb_dataflows())
  expect_false(anyNA(x$name))
  expect_true(all(ECB_SERIES$dataflow %in% x$dataflow_id))
  expect_error(quiet(ecb_get("EXR", "M.USD")), "number of dimensions")
})

test_that("the last month is there when it is given as a day, and M3 grows as the ECB says", {
  live()
  local_cache()
  x <- quiet(ecb_hicp(from = "2026-01", to = "2026-03"))
  expect_equal(quiet(ecb_hicp(from = min(x$date), to = max(x$date)))$value, x$value)
  # Weeks, the one that runs into the new year among them, and half-years
  weekly <- function(from, to) quiet(ecb_get("ILM", "W.U2.C.T000000.Z5.Z01", from, to))$TIME_PERIOD
  x <- weekly("2025", "2025")
  expect_equal(range(x), day(c("2025-01-06", "2025-12-29")))
  expect_equal(weekly(min(x), max(x)), x)
  half <- function(from, to) quiet(ecb_get("SAFE", "H.U2.ALL.A.0.0.0.D0.ZZZZ.DE.AL.WP", from, to))$TIME_PERIOD
  x <- half("2024", "2025")
  expect_equal(half(min(x), max(x)), x)
  # 3.6 per cent in the press release of 26 November 2026
  growth <- quiet(ecb_get("BSI", "M.U2.Y.V.M30.X.I.U2.2300.Z01.A", "2026-10", "2026-10"))
  expect_equal(growth$OBS_VALUE, 3.6, tolerance = 0.03)
})
