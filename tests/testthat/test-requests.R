# How the package asks the ECB for data and reads the reply. No network.

old_options <- options(readecb.cache_dir = tempfile("readecb-cache-"))

# Answer every request with `body`, and remember the addresses asked for.
fake_ecb <- function(body, status = 200L, type = "text/csv", env = parent.frame()) {
  seen <- new.env()
  seen$urls <- character()
  options(readecb.cache_dir = tempfile("readecb-cache-"))
  httr2::local_mocked_responses(function(req) {
    seen$urls <- c(seen$urls, req$url)
    httr2::response(status_code = status, url = req$url,
                    headers = list(`content-type` = type),
                    body = if (nzchar(body)) charToRaw(body) else raw())
  }, env = env)
  seen
}

csv <- function(...) paste0(paste(c(...), collapse = "\n"), "\n")
quiet <- function(x) suppressMessages(x)

mir <- csv(
  "KEY,FREQ,REF_AREA,BS_COUNT_SECTOR,TIME_PERIOD,OBS_VALUE",
  "MIR.M.FR.x,M,FR,2240,2026-09,3.5",
  "MIR.M.DE.x,M,DE,2240,2026-10,4.1",
  "MIR.M.DE.x,M,DE,2240,2026-09,4.0"
)

test_that("lending rates are the cost of borrowing for corporations", {
  seen <- fake_ecb(mir)
  out <- quiet(ecb_lending_rates(c("de", " fr ", "DE"), from = "2026-09"))
  expect_match(seen$urls, "/MIR/M.DE+FR.B.A2I.AM.R.A.2240.EUR.N?", fixed = TRUE)
  expect_match(seen$urls, "startPeriod=2026-09", fixed = TRUE)
  expect_equal(out$country, c("DE", "DE", "FR"))
  expect_equal(out$value, c(4.0, 4.1, 3.5))
  expect_equal(out$date, as.Date(c("2026-09-01", "2026-10-01", "2026-09-01")))
})

test_that("mortgage rates take several countries in any case", {
  seen <- fake_ecb(mir)
  out <- quiet(ecb_mortgage_rates(c("de", "fr")))
  expect_match(seen$urls, "/MIR/M.DE+FR.B.A2C.AM.R.A.2250.EUR.N?", fixed = TRUE)
  expect_equal(nrow(out), 3L)
})

test_that("a country the ECB has nothing for is named, not dropped in silence", {
  fake_ecb(mir)
  expect_warning(quiet(ecb_lending_rates(c("DE", "FR", "GB"))), "GB")
})

test_that("country codes are checked before anything is sent", {
  seen <- fake_ecb(mir)
  for (bad in list(character(), NA_character_, 1, "Germany", "D", "", NULL)) {
    expect_error(ecb_lending_rates(bad), "country")
    expect_error(ecb_mortgage_rates(bad), "country")
    expect_error(ecb_hicp(bad), "country")
  }
  expect_length(seen$urls, 0L)
})

test_that("codes stay as the ECB wrote them", {
  fake_ecb(csv(
    "KEY,ICP_ITEM,SEX,BLANK,TIME_PERIOD,OBS_VALUE",
    "a,000000,F,,2024-Q1,1.5",
    "b,011000,T,,2024-Q2,"
  ))
  out <- quiet(ecb_get("X", "Y"))
  again <- quiet(ecb_get("X", "Y"))
  expect_equal(out$ICP_ITEM, c("000000", "011000"))
  expect_equal(out$SEX, c("F", "T"))
  expect_equal(out$BLANK, c(NA_character_, NA_character_))
  expect_equal(out$OBS_VALUE, c(1.5, NA))
  expect_equal(out$TIME_PERIOD, as.Date(c("2024-01-01", "2024-04-01")))
  expect_identical(again, out)
})

test_that("a period with nothing in it says so", {
  fake_ecb("")
  expect_error(quiet(ecb_exchange_rate("BGN", from = "2026-01")), "no data", class = "readecb_no_data")
  fake_ecb("KEY,TIME_PERIOD,OBS_VALUE\n")
  expect_error(quiet(ecb_estr(from = "2030")), "from 2030", class = "readecb_no_data")
  fake_ecb('{"status":404}', status = 404L, type = "application/problem+json")
  expect_error(quiet(ecb_get("NOPE", "M")), "NOPE", class = "readecb_no_data")
})

test_that("the ECB's own explanation of a bad key is passed on", {
  fake_ecb('{"detail":"Validation error: Mismatch between the number of dimensions {5}.","status":400}',
           status = 400L, type = "application/problem+json")
  expect_error(quiet(ecb_get("EXR", "M.USD")), "Mismatch between the number of dimensions",
               class = "readecb_http_error")
})

test_that("a web page is not mistaken for data, and nothing bad is kept", {
  fake_ecb("<html>Sorry</html>", status = 200L, type = "text/html")
  expect_error(quiet(ecb_estr()), "web page", class = "readecb_http_error")
  expect_false(dir.exists(getOption("readecb.cache_dir")))
  fake_ecb("<html>Sorry</html>", status = 400L, type = "text/html")
  expect_error(quiet(ecb_estr()), "rate-limiting", class = "readecb_http_error")
  fake_ecb("something else\nand more\n")
  expect_error(quiet(ecb_estr()), "other than data", class = "readecb_http_error")
})

test_that("two different requests never share a cache file", {
  name <- function(key, q = "") ecb_cache_name("EXR", paste0("https://x/EXR/", key, q))
  expect_false(name("M.USD+GBP.EUR") == name("M.USD.GBP+EUR"))
  expect_false(name("M.USD.EUR", "?startPeriod=2024") == name("M.USD.EUR", "?endPeriod=2024"))
  expect_equal(name("M.USD.EUR"), name("M.USD.EUR"))
})

test_that("the cache answers the second call, and cache = FALSE asks again", {
  seen <- fake_ecb(mir)
  quiet(ecb_lending_rates("DE"))
  quiet(ecb_lending_rates("DE"))
  expect_length(seen$urls, 1L)
  quiet(ecb_lending_rates("DE", cache = FALSE))
  expect_length(seen$urls, 2L)
  files <- list.files(getOption("readecb.cache_dir"))
  expect_length(files, 1L)
  quiet(clear_cache())
  expect_length(list.files(getOption("readecb.cache_dir")), 0L)
})

test_that("a cache folder that cannot be written does not lose the data", {
  fake_ecb(mir)
  file <- tempfile()
  writeLines("a file, not a folder", file)
  options(readecb.cache_dir = file)
  expect_warning(out <- quiet(ecb_lending_rates("DE")), "Could not save")
  expect_equal(nrow(out), 3L)
})

test_that("dates the ECB would misread are refused", {
  seen <- fake_ecb(mir)
  for (bad in list("01/02/2024", "2024-13", "2024-02-30", "2024-Q5", "", NA, c("2024", "2025"),
                   "2024-1", "last year", list())) {
    expect_error(ecb_estr(from = bad), "from")
    expect_error(ecb_estr(to = bad), "to")
  }
  expect_length(seen$urls, 0L)
  good <- c("2024", "2024-Q1", "2024-03", "2024-03-15", "2024-W09", "2024-S2")
  expect_equal(vapply(good, ecb_period, "", arg = "from", USE.NAMES = FALSE), good)
  expect_equal(ecb_period(2024, "from"), "2024")
  expect_equal(ecb_period(as.Date("2024-03-15"), "from"), "2024-03-15")
})

test_that("a dataflow or key that is not one code is refused", {
  seen <- fake_ecb(mir)
  for (bad in list("", NA_character_, c("a", "b"), 1, "a b", "a?x=1", NULL)) {
    expect_error(quiet(ecb_get("EXR", bad)), "ECB code")
    expect_error(quiet(ecb_get(bad, "M")), "ECB code")
  }
  expect_length(seen$urls, 0L)
})

test_that("Euribor maturities are checked, and come back in order", {
  seen <- fake_ecb(csv(
    "KEY,PROVIDER_FM_ID,TIME_PERIOD,OBS_VALUE",
    "a,EURIBOR1YD_,2026-10,3.3", "b,EURIBOR3MD_,2026-10,2.8", "c,EURIBOR1MD_,2026-10,2.5"
  ))
  out <- quiet(ecb_euribor(c("12m", "3M", "1M")))
  expect_equal(out$tenor, c("1M", "3M", "12M"))
  expect_equal(out$value, c(2.5, 2.8, 3.3))
  expect_error(ecb_euribor("2M"), "1M.*3M.*6M.*12M")
  expect_error(ecb_euribor(character()), "tenor")
  expect_length(seen$urls, 1L)
})

test_that("yield curve maturities are checked, and come back in order", {
  seen <- fake_ecb(csv(
    "KEY,DATA_TYPE_FM,TIME_PERIOD,OBS_VALUE",
    "a,SR_10Y,2026-12-23,3.3", "b,SR_1Y6M,2026-12-23,3.02", "c,SR_2Y,2026-12-23,3.05"
  ))
  out <- quiet(ecb_yield_curve(c("10Y", "2y", "1Y6M")))
  expect_equal(out$tenor, c("1Y6M", "2Y", "10Y"))
  for (bad in list("2M", "31Y", "30Y1M", "ten", "10", "0Y", "1Y12M", NA, character())) {
    expect_error(ecb_yield_curve(bad), "tenor")
  }
  expect_equal(tenor_months(c("3M", "11M", "1Y", "1Y6M", "30Y")), c(3L, 11L, 12L, 18L, 360L))
  expect_length(seen$urls, 1L)
})

test_that("unknown currencies are refused by name", {
  expect_error(ecb_exchange_rate(c("USD", "XXX")), "XXX")
  expect_error(ecb_exchange_rate(NA), "NA")
  expect_error(ecb_exchange_rate(character()), "empty")
})

test_that("every kind of ECB period becomes its first day", {
  expect_equal(
    parse_ecb_date(c("2024-02-29", "2024-02", "2024-Q3", "2024-S1", "2024-S2", "2024")),
    as.Date(c("2024-02-29", "2024-02-01", "2024-07-01", "2024-01-01", "2024-07-01", "2024-01-01"))
  )
  # ISO 8601: week 1 holds 4 January, so it can start in the year before, and
  # 2020 has 53 weeks.
  weeks <- c("2024-W01", "2020-W01", "2020-W53", "2021-W01", "2026-W01")
  expect_equal(parse_ecb_date(weeks),
               as.Date(c("2024-01-01", "2019-12-30", "2020-12-28", "2021-01-04", "2025-12-29")))
  expect_equal(format(parse_ecb_date(weeks), "%G-W%V"), weeks)
  expect_equal(parse_ecb_date(c("2024-02-30", "x", NA)), as.Date(c(NA, NA, NA)))
  expect_length(parse_ecb_date(character()), 0L)
})

test_that("each dataflow gets its own name", {
  xml <- paste0(
    '<mes:Header><com:Name xml:lang="en">Not a dataflow</com:Name></mes:Header><str:Dataflows>',
    '<str:Dataflow urn="a" agencyID="ECB" id="AAA" version="1.0"><com:Name xml:lang="en">First &amp; one</com:Name>',
    '<Ref id="ECB_X1"/></str:Dataflow>',
    '<str:Dataflow id="BBB"><Ref id="ECB_X2"/></str:Dataflow>',
    '<str:Dataflow id="CCC"><com:Name>Third</com:Name></str:Dataflow></str:Dataflows>'
  )
  fake_ecb(xml, type = "application/xml")
  out <- quiet(list_ecb_dataflows())
  expect_equal(out$dataflow_id, c("AAA", "BBB", "CCC"))
  expect_equal(out$name, c("First & one", NA, "Third"))
  fake_ecb("<x/>", type = "application/xml")
  expect_error(quiet(list_ecb_dataflows()), "no list")
})

test_that("the currency list has no repeats and dates the ended ones", {
  x <- list_exchange_rates()
  expect_false(anyDuplicated(x$code) > 0)
  expect_true(all(grepl("^[A-Z]{3}$", x$code)))
  expect_true(is.na(x$last[x$code == "USD"]))
  # The lev ended when Bulgaria joined the euro, the kuna when Croatia did.
  expect_equal(x$last[x$code == "BGN"], as.Date("2025-12-01"))
  expect_equal(x$last[x$code == "HRK"], as.Date("2022-12-01"))
})

options(old_options)
