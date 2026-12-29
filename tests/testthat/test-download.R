# What happens when the ECB's website is down, has changed or sends something odd

page <- "<!DOCTYPE html><html><body><h1>This page has moved</h1></body></html>"

test_that("every function that downloads stops with a plain message if the site is down or has changed", {
  dir <- local_cache()
  calls <- list(ecb_policy_rates, ecb_estr, ecb_euribor, ecb_yield_curve, ecb_mortgage_rates, ecb_lending_rates, ecb_money_supply,
                ecb_hicp, function() ecb_hicp(measure = "monthly_rate"), ecb_exchange_rate, function() ecb_get("X", "Y"), list_ecb_dataflows)
  for (f in calls) {
    local_ecb_down()
    expect_error(quiet(f()), "Could not get this from the European Central Bank.*Could not resolve host.*internet connection")
    local_ecb(page, type = "text/html")
    expect_error(quiet(f()), "web page in place of data")
    local_ecb(page)
    expect_error(quiet(f()), "something other than data|not a list of dataflows")
  }
  local_ecb(page, status = 400L, type = "text/html")
  expect_error(quiet(ecb_estr()), "limiting requests.*HTTP 400.*Wait a few minutes")
  local_ecb("Too many requests", status = 429L, type = "text/plain")
  expect_error(quiet(ecb_estr()), "limiting requests.*HTTP 429.*Wait a few minutes")
  local_ecb("{}", status = 503L, type = "application/problem+json")
  expect_error(quiet(ecb_estr()), "HTTP 503")
  expect_length(list.files(dir), 0L)
})

test_that("a reply with another layout is refused", {
  local_cache()
  for (x in list(c("KEY,TIME_PERIOD,VALUE", "a,2024,1"), c("KEY,TIME_PERIOD,OBS_VALUE", "a,2024,n/a"), c("KEY,TIME_PERIOD,OBS_VALUE", "a,May 2024,1"))) {
    local_ecb(x)
    expect_error(quiet(ecb_get("X", "Y", cache = FALSE)), "changed the layout", class = "readecb_layout_error")
  }
})

test_that("a reply that cannot be read is not saved, and does not replace a good copy", {
  dir <- local_cache()
  cut <- c(RATES[1:3], "MIR.M.DE.B.A2I.AM.R.A.2240.EUR.N,M,DE,2026-0,3.9")
  other <- sub("A2I", "A2C", RATES)
  ask <- function() quiet(ecb_lending_rates(c("DE", "FR")))
  for (x in list(cut, other)) {
    local_ecb(x)
    expect_error(ask(), class = "readecb_layout_error")
    expect_length(list.files(dir), 0L)
  }
  local_ecb(RATES)
  good <- ask()
  Sys.setFileTime(list.files(dir, full.names = TRUE), Sys.time() - 5 * 86400)
  local_ecb(cut)
  expect_warning(expect_identical(ask(), good), "copy saved on.*date that cannot be read")
  local_ecb(other)
  expect_warning(expect_identical(ask(), good), "copy saved on.*not asked for")
})

test_that("an unknown code is named, and the ECB's own reason is passed on", {
  local_cache()
  local_ecb('{"detail":"No Series was returned","status":404}', 404L, "application/problem+json")
  expect_error(quiet(ecb_lending_rates("XX")), "no series for the country \"XX\"")
  expect_error(quiet(ecb_get("NOPE", "M")), "no series \"M\" in the dataflow \"NOPE\"")
  local_ecb('{"detail":"Validation error: Mismatch between the number of dimensions {5}.","status":400}', 400L, "application/problem+json")
  expect_error(quiet(ecb_get("EXR", "M.USD")), "Mismatch between the number of dimensions {5}", fixed = TRUE)
})

test_that("a saved copy is used for a day, and later only with a warning that gives its date", {
  dir <- local_cache()
  ask <- function(cache = TRUE) quiet(ecb_lending_rates(c("DE", "FR"), cache = cache))
  seen <- local_ecb(RATES)
  x <- ask()
  expect_identical(ask(), x)
  expect_length(seen$urls, 1L)
  ask(cache = FALSE)
  expect_length(seen$urls, 2L)
  expect_length(list.files(dir), 1L)

  local_ecb_down()
  expect_error(ask(cache = FALSE), "copy saved on .*cache = TRUE")
  then <- Sys.time() - 5 * 86400
  Sys.setFileTime(list.files(dir, full.names = TRUE), then)
  expect_warning(y <- ask(), format(then, "%Y-%m-%d"))
  expect_identical(y, x)
  # A bad reply does not replace the good copy either.
  local_ecb(page, type = "text/html")
  expect_warning(expect_identical(ask(), x), "web page")
  local_ecb(sub("3.76", "3.77", RATES))
  expect_equal(ask()$value[3], 3.77)
})

test_that("a folder that cannot be written to does not lose the data", {
  local_ecb(RATES)
  file <- withr::local_tempfile(lines = "a file, not a folder")
  withr::local_options(readecb.cache_dir = file)
  expect_warning(x <- quiet(ecb_lending_rates(c("DE", "FR"))), "Could not save")
  expect_equal(nrow(x), 3L)
})

test_that("a server that asks for an hour's wait is not waited for", {
  busy <- function(...) httr2::response(503L, headers = list(...))
  expect_true(worth_a_wait(busy()))
  expect_true(worth_a_wait(busy(`Retry-After` = "5")))
  expect_false(worth_a_wait(busy(`Retry-After` = "3600")))
})

test_that("clearing the cache leaves other files in the folder alone", {
  dir <- local_cache()
  local_ecb(RATES)
  quiet(ecb_lending_rates(c("DE", "FR")))
  writeLines("KEY,FREQ", file.path(dir, "EXR_M_USD_EUR_SP00_A.csv")) # a name given by version 0.1.5
  file.create(file.path(dir, "dataflows.rds"))
  dir.create(file.path(dir, "results"))
  own <- c("GDP_2024.csv", "results/model.csv", "thesis.docx")
  for (f in own) writeLines("a,b", file.path(dir, f))
  expect_equal(quiet(clear_cache()), 3L)
  expect_setequal(list.files(dir, recursive = TRUE), own)
})
