test_that("wrong input stops at once, with the name of the argument", {
  local_cache()
  seen  <- local_ecb(RATES)
  wrong <- function(call, message) expect_error(call, message, fixed = TRUE)
  for (x in list(character(), NA_character_, 1, "Germany", "D", "", NULL)) {
    wrong(ecb_lending_rates(x), "`country` must be one or more codes")
    wrong(ecb_mortgage_rates(x), "`country` must be one or more codes")
    wrong(ecb_hicp(x), "`country` must be one or more codes")
  }
  for (x in list("01/02/2024", "2024-13", "2024-02-30", "2024-Q5", "", NA, c("2024", "2025"), "2024-1", 202401, list())) {
    wrong(ecb_estr(from = x), "`from` must be one year, quarter, month or day")
    wrong(ecb_hicp(measure = "monthly_rate", to = x), "`to` must be one year, quarter, month or day")
  }
  wrong(ecb_estr("2024-02", "2024-01"), "`from` (2024-02) must not be after `to` (2024-01)")
  wrong(ecb_estr(cache = NA), "`cache` must be `TRUE` or `FALSE`")
  wrong(list_ecb_dataflows(cache = "no"), "`cache` must be")
  wrong(ecb_euribor("2M"), "`tenor` must be one or more of \"1M\", \"3M\", \"6M\", or \"12M\"")
  wrong(ecb_euribor(character()), "`tenor` must be")
  for (x in list("2M", "361M", "0M", "999M", "1Y18M", "31Y", "30Y1M", "ten", "10", "0Y", "1Y12M", NA, 10, character())) {
    wrong(ecb_yield_curve(x), "`tenor` must be from \"3M\" to \"30Y\"")
  }
  wrong(ecb_money_supply("M4"), "`aggregate` must be one of")
  wrong(ecb_money_supply(c("M1", "M2")), "`aggregate` must be one of")
  wrong(ecb_hicp(measure = "core"), "`measure` must be one of")
  wrong(ecb_exchange_rate(c("USD", "XXX")), "`currency` must be one or more of")
  wrong(ecb_exchange_rate(NA), "`currency` must be")
  wrong(ecb_exchange_rate(frequency = "weekly"), "`frequency` must be one of \"monthly\" or \"daily\"")
  for (x in list("", NA_character_, c("a", "b"), 1, "a b", "a?x=1", "EXR/M", NULL)) {
    wrong(ecb_get("EXR", x), "`key` must be one code of the ECB")
    wrong(ecb_get(x, "M"), "`dataflow` must be one code of the ECB")
  }
  withr::local_options(readecb.cache_ttl = "long")
  file.create(file.path(getOption("readecb.cache_dir"), copy_name("X", paste0(ECB_API, "data/X/Y?format=csvdata&detail=dataonly"))))
  wrong(ecb_get("X", "Y"), "readecb.cache_ttl")
  expect_length(seen$urls, 0L)
})

test_that("periods can be written in all of the ECB's ways", {
  good <- c("2024", "2024-Q1", "2024-03", "2024-03-15", "2024-W09", "2024-S2")
  expect_equal(vapply(good, check_period, "", arg = "from", USE.NAMES = FALSE), good)
  expect_equal(check_period(2024, "from"), "2024")
  expect_equal(check_period(day("2024-03-15"), "from"), "2024-03-15")
  expect_equal(check_range("2024-06", "2024"), list(from = "2024-06", to = "2024"))
  expect_equal(check_range("2024-06-30", "2024-Q2")$to, "2024-Q2")
  ends <- day(c("2024-12-31", "2024-03-31", "2024-03-31", "2024-03-15", "2024-03-03", "2024-12-31"))
  for (i in seq_along(good)) expect_equal(period_end(good[i]), ends[i])
})

test_that("a day stands for the period of the series that it is in", {
  fit <- function(from, to, key) unlist(unname(fit_range(check_range(from, to), key)))
  expect_equal(fit(day("2026-01-01"), day("2026-03-01"), "M.U2.N"), c("2026-01", "2026-03"))
  expect_equal(fit("2026-01-15", "2026-03-15", "M.U2.N"), c("2026-01", "2026-03"))
  expect_equal(fit("2026-02", "2026-12-31", "Q.Y"), c("2026-Q1", "2026-Q4"))
  expect_equal(fit("2026-03-31", "2026-04-01", "Q.Y"), c("2026-Q1", "2026-Q2"))
  expect_equal(fit("2025-Q3", "2026-01-01", "A.N"), c("2025", "2026"))
  expect_equal(fit("2026-06-30", "2026-07", "H.N"), c("2026-S1", "2026-S2"))
  # The first week of 2026 starts in December, and 2026-W09 ends in March
  expect_equal(fit("2026-W01", "2026-W09", "M.U2.N"), c("2025-12", "2026-03"))
  # Nothing to do: periods as long as the series' own or longer, days for days
  for (x in c("2026-02", "2026-Q1", "2026-S1", "2026")) expect_equal(fit(x, x, "M.U2.N"), c(x, x))
  expect_equal(fit("2026-Q1", "2026", "Q.Y"), c("2026-Q1", "2026"))
  for (key in c("D.USD", "B.EU000A2X2A25.WT", "D+M.USD", ".USD")) {
    expect_equal(fit("2026-01-15", "2026-03", key), c("2026-01-15", "2026-03"))
  }
  expect_equal(fit_range(list(from = NULL, to = "2026-03-01"), "M.X"), list(from = NULL, to = "2026-03"))
})

test_that("a weekly series ends with the last week that starts in the range", {
  fit <- function(from, to) unlist(unname(fit_range(check_range(from, to), "W.U2")))
  # The Mondays in the results, given back
  expect_equal(fit(day("2026-10-05"), day("2026-11-23")), c("2026-W41", "2026-W48"))
  expect_equal(fit("2026-10-08", "2026-11-29"), c("2026-W41", "2026-W48"))
  expect_equal(fit("2026-W41", "2026-W48"), c("2026-W41", "2026-W48"))
  # 30 November 2026 is a Monday
  expect_equal(fit("2026-10", "2026-11"), c("2026-10", "2026-W49"))
  # The ISO year is not the calendar year: 2026-W01 starts on 29 December 2025
  expect_equal(fit("2025", "2025"), c("2025", "2026-W01"))
  expect_equal(fit("2027-01-01", "2027-01-01"), c("2026-W53", "2026-W53"))
  # Every week is in one year, and no week is in two
  monday <- day("2017-01-02") + 7 * (0:520)
  hits <- vapply(2016:2027, function(y) {
    r <- fit_range(check_range(y, y), "W.U2")
    monday >= period_start(r$from) & monday + 6 <= period_end(r$to)
  }, logical(length(monday)))
  expect_true(all(rowSums(hits) == 1))
  expect_equal((2016:2027)[max.col(hits)], as.integer(format(monday, "%Y")))
})

test_that("every period becomes its first day", {
  expect_equal(period_start(c("2024-02-29", "2024-02", "2024-Q3", "2024-S1", "2024-S2", "2024")),
               day(c("2024-02-29", "2024-02-01", "2024-07-01", "2024-01-01", "2024-07-01", "2024-01-01")))
  # ISO 8601: week 1 holds 4 January, so it can start in the year before, and 2020
  # has 53 weeks.
  weeks <- c("2024-W01", "2020-W01", "2020-W53", "2021-W01", "2026-W01")
  expect_equal(period_start(weeks), day(c("2024-01-01", "2019-12-30", "2020-12-28", "2021-01-04", "2025-12-29")))
  expect_equal(period_start(c("2024-02-30", "x", NA)), day(c(NA, NA, NA)))
})
