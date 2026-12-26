test_that("parse_ecb_date handles daily dates", {
  x <- c("2024-01-15", "2024-06-30")
  result <- readecb:::parse_ecb_date(x)
  expect_s3_class(result, "Date")
  expect_equal(result, as.Date(c("2024-01-15", "2024-06-30")))
})

test_that("parse_ecb_date handles monthly dates", {
  x <- c("2024-01", "2024-12")
  result <- readecb:::parse_ecb_date(x)
  expect_s3_class(result, "Date")
  expect_equal(result, as.Date(c("2024-01-01", "2024-12-01")))
})

test_that("parse_ecb_date handles quarterly dates", {
  x <- c("2024-Q1", "2024-Q2", "2024-Q3", "2024-Q4")
  result <- readecb:::parse_ecb_date(x)
  expect_equal(result, as.Date(c("2024-01-01", "2024-04-01",
                                  "2024-07-01", "2024-10-01")))
})

test_that("parse_ecb_date handles annual dates", {
  x <- c("2020", "2024")
  result <- readecb:::parse_ecb_date(x)
  expect_equal(result, as.Date(c("2020-01-01", "2024-01-01")))
})

test_that("parse_ecb_date returns NA for unrecognised formats", {
  x <- c("not-a-date", "2024-X01", "")
  result <- readecb:::parse_ecb_date(x)
  expect_true(all(is.na(result)))
})

test_that("ecb_request sets connect and stall timeouts", {
  req <- readecb:::ecb_request("https://data-api.ecb.europa.eu/service/data/FM/x")
  expect_equal(req$options$connecttimeout, 20L)
  expect_equal(req$options$low_speed_limit, 1L)
  expect_equal(req$options$low_speed_time, 60L)
  expect_null(req$options$timeout_ms)
})

test_that("readecb.timeout adds a hard cap and is validated", {
  op <- options(readecb.timeout = 90)
  on.exit(options(op), add = TRUE)
  req <- readecb:::ecb_request("https://data-api.ecb.europa.eu/service/data/FM/x")
  expect_equal(req$options$timeout_ms, 90000)

  options(readecb.timeout = "soon")
  expect_error(readecb:::ecb_request("https://example.org"), "readecb.timeout")
})

test_that("a stalled transfer surfaces as the informative connection error", {
  op <- options(readecb.cache_dir = tempfile("readecb-cache-"))
  on.exit(options(op), add = TRUE)
  httr2::local_mocked_responses(function(req) {
    stop("Timeout was reached [data-api.ecb.europa.eu]: Operation too slow")
  })
  expect_error(
    readecb:::ecb_fetch("FM", "x", cache = FALSE),
    "Failed to connect to the ECB Data Portal API"
  )
})
