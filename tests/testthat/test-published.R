# Live values against figures published elsewhere: ECB press releases, the
# ECB's table of key rates, and Eurostat. A wrong series fails here, where a
# test of shape or plausibility would pass.

live <- function() {
  skip_on_cran()
  skip_if_offline()
}

test_that("borrowing costs match the ECB press release for December 2024", {
  live()
  # "Euro area bank interest rate statistics: December 2024", 4 February 2025:
  # companies 4.36%, house purchase 3.39%.
  firms <- expect_ecb(ecb_lending_rates(from = "2024-12", to = "2024-12"))
  homes <- expect_ecb(ecb_mortgage_rates(from = "2024-12", to = "2024-12"))
  expect_equal(firms$value, 4.36, tolerance = 0.02 / 4.36)
  expect_equal(homes$value, 3.39, tolerance = 0.02 / 3.39)
})

test_that("inflation peaked at 10.6% in October 2022, and the index is 2025 = 100", {
  live()
  rate <- expect_ecb(ecb_hicp(from = "2022", to = "2023"))
  expect_equal(max(rate$value), 10.6)
  expect_equal(rate$date[which.max(rate$value)], as.Date("2022-10-01"))
  index <- expect_ecb(ecb_hicp(measure = "index", from = "2025", to = "2025"))
  expect_equal(nrow(index), 12L)
  expect_equal(mean(index$value), 100, tolerance = 1e-4)
})

test_that("policy rates follow the ECB's table of key rates in October 2008", {
  live()
  x <- expect_ecb(ecb_policy_rates(from = "2008-10-08", to = "2008-10-15"))
  on <- function(day, rate) x$value[x$date == as.Date(day) & x$rate == rate]
  expect_equal(on("2008-10-08", "Deposit facility rate"), 2.75)
  expect_equal(on("2008-10-08", "Marginal lending rate"), 4.75)
  expect_equal(on("2008-10-09", "Deposit facility rate"), 3.25)
  expect_equal(on("2008-10-09", "Marginal lending rate"), 4.25)
  expect_equal(on("2008-10-14", "Main refinancing rate"), 4.25)
  expect_equal(on("2008-10-15", "Main refinancing rate"), 3.75)
})

test_that("daily rates match the days they were published", {
  live()
  fx <- expect_ecb(ecb_exchange_rate("USD", "daily", from = "2024-01-02", to = "2024-01-02"))
  expect_equal(fx$value, 1.0956)
  estr <- expect_ecb(ecb_estr(to = "2019-10-01"))
  expect_equal(estr$date, as.Date("2019-10-01"))
  expect_equal(estr$value, -0.549)
  curve <- expect_ecb(ecb_yield_curve("10Y", to = "2004-09-06"))
  expect_equal(curve$date, as.Date("2004-09-06"))
})

test_that("the lev and other ended currencies stop where the list says", {
  live()
  lev <- expect_ecb(ecb_exchange_rate("BGN", from = "2025-06"))
  expect_equal(max(lev$date), as.Date("2025-12-01"))
  # Fixed at 1.95583 per euro.
  expect_equal(unique(lev$value), 1.9558)
  drachma <- expect_ecb(ecb_exchange_rate("GRD"))
  expect_equal(max(drachma$date), list_exchange_rates()$last[list_exchange_rates()$code == "GRD"])
})

test_that("codes keep their zeros, and dataflows have names", {
  live()
  x <- expect_ecb(ecb_get("HICP", "M.U2.N.000000.4D0.ANR", from = "2026-01", to = "2026-01"))
  expect_identical(x$ICP_ITEM, "000000")
  flows <- expect_ecb(list_ecb_dataflows())
  expect_false(anyNA(flows$name))
  expect_match(flows$name[flows$dataflow_id == "EXR"], "Exchange", ignore.case = TRUE)
})

test_that("a key the ECB refuses gives its reason", {
  live()
  err <- tryCatch(ecb_get("EXR", "M.USD"), error = identity)
  skip_if(!inherits(err, "readecb_http_error") || grepl("web page|rate-limiting", conditionMessage(err)),
          "ECB Data Portal unavailable")
  expect_match(conditionMessage(err), "number of dimensions")
})
