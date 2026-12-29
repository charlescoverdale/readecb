# What the functions ask the ECB for, and what they make of the reply

test_that("lending rates are the cost of borrowing for corporations, by country", {
  local_cache()
  seen <- local_ecb(RATES)
  x <- quiet(ecb_lending_rates(c("fr", " de ", "DE"), from = "2026-09", to = "2026"))
  expect_match(seen$urls, "/MIR/M.DE+FR.B.A2I.AM.R.A.2240.EUR.N?", fixed = TRUE)
  expect_match(seen$urls, "&startPeriod=2026-09&endPeriod=2026", fixed = TRUE)
  expect_equal(x, data.frame(date = day(c("2026-09-01", "2026-10-01", "2026-10-01")),
                             country = c("DE", "DE", "FR"), value = c(3.98, 3.99, 3.76)))
})

test_that("a series that was not asked for is refused", {
  local_cache()
  local_ecb(RATES)
  expect_error(quiet(ecb_mortgage_rates(c("DE", "FR"))), "A2I.AM.R.A.2240.EUR.N.*not asked for", class = "readecb_layout_error")
  expect_error(quiet(ecb_lending_rates("DE", cache = FALSE)), "MIR.M.FR", class = "readecb_layout_error")
})

test_that("a code the ECB has nothing for is named", {
  local_cache()
  local_ecb(RATES)
  expect_warning(x <- quiet(ecb_lending_rates(c("DE", "FR", "GB"))), "nothing for the country \"GB\"")
  expect_equal(unique(x$country), c("DE", "FR"))
})

test_that("with nothing in the range the table is empty, with the usual columns, and there is a warning", {
  local_cache()
  local_ecb("")
  calls <- list(
    date.value = function() ecb_estr("2030"), date.value = function() ecb_money_supply(from = "2030"),
    date.rate.value = function() ecb_policy_rates("2030"), date.tenor.value = function() ecb_euribor(from = "2030"),
    date.tenor.value = function() ecb_yield_curve(from = "2030"), date.country.value = function() ecb_hicp(from = "2030"),
    date.country.value = function() ecb_hicp(measure = "monthly_rate", from = "2030"),
    date.country.value = function() ecb_lending_rates(from = "2030"), date.country.value = function() ecb_mortgage_rates(from = "2030"),
    date.currency.value = function() ecb_exchange_rate("BGN", from = "2030"),
    KEY.TIME_PERIOD.OBS_VALUE = function() ecb_get("X", "Y", from = "2030")
  )
  for (i in seq_along(calls)) {
    expect_warning(x <- quiet(calls[[i]]()), "nothing from 20(30|29-12).*table is empty")
    expect_equal(paste(names(x), collapse = "."), names(calls)[i])
    expect_equal(nrow(x), 0L)
    expect_s3_class(x[[grep("date|TIME", names(x))]], "Date")
    expect_type(x[[length(x)]], "double")
  }
})

test_that("policy rates have their names, and days without a figure are left out", {
  local_cache()
  local_ecb(c("KEY,TIME_PERIOD,OBS_VALUE", "FM.D.U2.EUR.4F.KR.MRR_RT.LEV,2026-12-28,2.9", "FM.D.U2.EUR.4F.KR.DFR.LEV,2026-12-27,",
              "FM.D.U2.EUR.4F.KR.DFR.LEV,2026-12-28,2.75", "FM.D.U2.EUR.4F.KR.MLFR.LEV,2026-12-28,3.15"))
  x <- quiet(ecb_policy_rates())
  expect_equal(x$rate, c("Deposit facility rate", "Main refinancing rate", "Marginal lending rate"))
  expect_equal(x$value, c(2.75, 2.9, 3.15))
})

test_that("maturities come back from short to long", {
  local_cache()
  seen <- local_ecb(c("KEY,TIME_PERIOD,OBS_VALUE", "FM.M.U2.EUR.RT.MM.EURIBOR1YD_.HSTA,2026-11,1.25",
                      "FM.M.U2.EUR.RT.MM.EURIBOR3MD_.HSTA,2026-11,1.5"))
  x <- quiet(ecb_euribor(c("12m", "3M")))
  expect_match(seen$urls, "/FM/M.U2.EUR.RT.MM.EURIBOR3MD_+EURIBOR1YD_.HSTA?", fixed = TRUE)
  expect_equal(x$tenor, c("3M", "12M"))
  expect_equal(x$value, c(1.5, 1.25))

  local_ecb(c("KEY,TIME_PERIOD,OBS_VALUE", "YC.B.U2.EUR.4F.G_N_A.SV_C_YM.SR_10Y,2026-12-24,3.2999501532",
              "YC.B.U2.EUR.4F.G_N_A.SV_C_YM.SR_1Y6M,2026-12-24,3.0234722735"))
  x <- quiet(ecb_yield_curve(c("10Y", "1y6m")))
  expect_equal(x$tenor, c("1Y6M", "10Y"))
  expect_equal(tenor_months(c("3M", "11M", "1Y", "1Y6M", "30Y")), c(3L, 11L, 12L, 18L, 360L))
  # Months alone are written the ECB's way, and count once
  seen <- local_ecb(c("KEY,TIME_PERIOD,OBS_VALUE", paste0("YC.B.U2.EUR.4F.G_N_A.SV_C_YM.SR_", c("11M", "1Y", "1Y6M", "4Y", "30Y"), ",2026-12-24,3")))
  x <- quiet(ecb_yield_curve(c("360M", "48m", "18M", "1Y6M", "12M", "11M")))
  expect_match(seen$urls, "SR_11M+SR_1Y+SR_1Y6M+SR_4Y+SR_30Y?", fixed = TRUE)
  expect_equal(x$tenor, c("11M", "1Y", "1Y6M", "4Y", "30Y"))
})

# The index of the euro area, and the monthly rate that Eurostat publishes for it
# (table prc_hicp_minr, unit RCH_M, read on 28 December 2026).
month <- c(paste0("2025-", sprintf("%02d", 2:12)), paste0("2026-", sprintf("%02d", 1:10)))
index <- c(98.84, 99.45, 100.01, 99.96, 100.26, 100.29, 100.43, 100.52, 100.74, 100.45, 100.63,
           100.07, 100.71, 101.99, 103.04, 103.13, 103.02, 103.24, 103.69, 104.32, 104.8)
rate  <- c(NA, 0.6, 0.6, 0, 0.3, 0, 0.1, 0.1, 0.2, -0.3, 0.2, -0.6, 0.6, 1.3, 1, 0.1, -0.1, 0.2, 0.4, 0.6, 0.5)
hicp  <- function(i) c("KEY,TIME_PERIOD,OBS_VALUE", paste0("HICP.M.U2.N.000000.4D0.INX,", month[i], ",", index[i]))

test_that("the monthly rate is Eurostat's, and starts in the month asked for", {
  local_cache()
  seen <- local_ecb(hicp(seq_along(month)))
  x <- quiet(ecb_hicp(measure = "monthly_rate", from = "2025-Q2"))
  expect_match(seen$urls, "startPeriod=2025-03", fixed = TRUE)
  expect_equal(x$date, day(paste0(month[-(1:2)], "-01")))
  expect_equal(x$value, rate[-(1:2)])
  # All there is: the first month has nothing before it.
  expect_equal(quiet(ecb_hicp(measure = "monthly_rate"))$value, rate[-1])
})

test_that("there is no monthly rate after a gap in the index", {
  local_cache()
  local_ecb(hicp(c(1:3, 6:8)))
  x <- quiet(ecb_hicp(measure = "monthly_rate"))
  expect_equal(format(x$date, "%Y-%m"), month[c(2:3, 7:8)])
  expect_equal(x$value, rate[c(2:3, 7:8)])
})

test_that("ecb_get() leaves the ECB's codes as they are", {
  local_cache()
  local_ecb(c("KEY,ICP_ITEM,SEX,BLANK,TIME_PERIOD,OBS_VALUE", "a,000000,F,,2024-Q1,1.5", "b,011000,T,,2024-W02,"))
  x <- quiet(ecb_get("X", "Y"))
  expect_equal(x$ICP_ITEM, c("000000", "011000"))
  expect_equal(x$SEX, c("F", "T"))
  expect_equal(x$TIME_PERIOD, day(c("2024-01-01", "2024-01-08")))
  expect_equal(x$OBS_VALUE, c(1.5, NA))
  expect_identical(quiet(ecb_get("X", "Y")), x) # from the saved copy
})

test_that("each dataflow gets its own name", {
  local_cache()
  local_ecb(paste0(
    '<mes:Header><com:Name xml:lang="en">Not a dataflow</com:Name></mes:Header><str:Dataflows>',
    '<str:Dataflow urn="a" agencyID="ECB" id="AAA" version="1.0"><com:Name xml:lang="en">First &amp; one</com:Name>',
    '<Ref id="ECB_X1"/></str:Dataflow><str:Dataflow id="BBB"><Ref id="ECB_X2"/></str:Dataflow>\n',
    '<str:Dataflow id="CCC"><com:Name>Third</com:Name></str:Dataflow></str:Dataflows>'
  ), type = "application/xml")
  x <- quiet(list_ecb_dataflows())
  expect_equal(x, data.frame(dataflow_id = c("AAA", "BBB", "CCC"), name = c("First & one", NA, "Third")))
  expect_identical(quiet(list_ecb_dataflows()), x)
})
