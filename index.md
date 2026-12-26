# readecb

[![CRAN
status](https://www.r-pkg.org/badges/version/readecb)](https://CRAN.R-project.org/package=readecb)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/readecb)](https://CRAN.R-project.org/package=readecb)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/readecb)](https://CRAN.R-project.org/package=readecb)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

An R package for accessing data published by the [European Central
Bank](https://www.ecb.europa.eu/) (ECB) via the [ECB Data Portal
API](https://data.ecb.europa.eu).

## What is the ECB?

The European Central Bank is the central bank for the euro area. It sets
monetary policy for the 21 countries that use the euro: most
importantly, the key interest rates that determine the cost of borrowing
across the eurozone. It also publishes statistics on exchange rates,
inflation, money supply, lending conditions and government bond yields.

All of this data is free on the ECB Data Portal. To read it from a
script you need to know its series keys: strings like
`FM/D.U2.EUR.4F.KR.MRR_RT.LEV` that encode the dataflow, frequency,
area, currency and instrument. The functions in this package know the
keys for you.

------------------------------------------------------------------------

## How is readecb different from the `ecb` package?

The existing [`ecb`](https://cran.r-project.org/package=ecb) package is
a general interface to the same data, and works well if you know the key
you need. `readecb` has named functions for the series people use most,
so you can call
[`ecb_policy_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_policy_rates.md)
or
[`ecb_hicp()`](https://charlescoverdale.github.io/readecb/reference/ecb_hicp.md)
without looking up a key. It also keeps downloads for a day, and needs
only httr2 and cli.

------------------------------------------------------------------------

## Installation

``` r

install.packages("readecb")

# Or install the development version from GitHub
# install.packages("remotes")
remotes::install_github("charlescoverdale/readecb")
```

------------------------------------------------------------------------

## Functions

| Category | Function | Returns |
|----|----|----|
| Interest rates | [`ecb_policy_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_policy_rates.md) | Main refinancing rate, deposit facility rate, and marginal lending rate (daily) |
| Interest rates | `ecb_euribor(tenor)` | EURIBOR at 1M, 3M, 6M, or 12M (monthly averages) |
| Interest rates | [`ecb_estr()`](https://charlescoverdale.github.io/readecb/reference/ecb_estr.md) | Euro short-term rate, the ECB’s benchmark overnight rate that replaced EONIA (daily, from October 2019) |
| Interest rates | `ecb_mortgage_rates(country)` | Cost of borrowing for house purchase, by country (monthly) |
| Interest rates | `ecb_lending_rates(country)` | Cost of borrowing for companies, by country (monthly) |
| Prices | `ecb_hicp(country, measure)` | Harmonised Index of Consumer Prices: annual rate, index level, or monthly rate |
| Exchange rates | `ecb_exchange_rate(currency, frequency)` | Exchange rates against the euro (daily, or monthly averages) |
| Exchange rates | [`list_exchange_rates()`](https://charlescoverdale.github.io/readecb/reference/list_exchange_rates.md) | Currency codes, and when each one ended (no download needed) |
| Macro | [`ecb_gdp()`](https://charlescoverdale.github.io/readecb/reference/ecb_gdp.md) | Quarterly euro area real GDP in EUR millions (chain-linked volumes, seasonally adjusted) |
| Macro | [`ecb_unemployment()`](https://charlescoverdale.github.io/readecb/reference/ecb_unemployment.md) | Monthly euro area harmonised unemployment rate (%) |
| Macro | [`ecb_government_debt()`](https://charlescoverdale.github.io/readecb/reference/ecb_government_debt.md) | Annual euro area government debt (% of GDP) |
| Financial markets | `ecb_yield_curve(tenor)` | Spot yields on AAA-rated euro area government bonds, 3 months to 30 years (daily) |
| Financial markets | `ecb_money_supply(aggregate)` | M1, M2, or M3 in EUR millions (monthly, not seasonally adjusted) |
| Generic | `ecb_get(dataflow, key)` | Any ECB dataflow, by key |
| Generic | [`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md) | All available dataflows |
| Cache | [`clear_cache()`](https://charlescoverdale.github.io/readecb/reference/clear_cache.md) | Deletes all locally cached ECB files |

Every download function takes `from` and `to`: a year (`"2024"`),
quarter (`"2024-Q1"`), month (`"2024-03"`), day (`"2024-03-15"`) or
`Date`.

------------------------------------------------------------------------

## Examples

### 1. What has the ECB done to interest rates since the inflation shock?

The rates come back for every day. Keep the days they changed:

``` r

library(readecb)

rates <- ecb_policy_rates(from = "2022")
deposit <- subset(rates, rate == "Deposit facility rate")
changes <- deposit[c(TRUE, diff(deposit$value) != 0), c("date", "value")]
print(changes, row.names = FALSE)
#>        date value
#>  2022-01-01 -0.50
#>  2022-07-27  0.00
#>  2022-09-14  0.75
#>  2022-11-02  1.50
#>  2022-12-21  2.00
#>  2023-02-08  2.50
#>  2023-03-22  3.00
#>  2023-05-10  3.25
#>  2023-06-21  3.50
#>  2023-08-02  3.75
#>  2023-09-20  4.00
#>  2024-06-12  3.75
#>  2024-09-18  3.50
#>  2024-10-23  3.25
#>  2024-12-18  3.00
#>  2025-02-05  2.75
#>  2025-03-12  2.50
#>  2025-04-23  2.25
#>  2025-06-11  2.00
#>  2026-06-17  2.25
#>  2026-09-16  2.50
#>  2026-12-23  2.75
```

### 2. How has the euro moved against the dollar?

``` r

fx <- ecb_exchange_rate("USD", from = "2020")
head(fx)
#>         date currency    value
#> 1 2020-01-01      USD 1.110036
#> 2 2020-02-01      USD 1.090500
#> 3 2020-03-01      USD 1.106341
#> 4 2020-04-01      USD 1.086190
#> 5 2020-05-01      USD 1.090185
#> 6 2020-06-01      USD 1.125459

# Several currencies at once
fx_multi <- ecb_exchange_rate(c("USD", "GBP", "JPY"), from = "2024")
aggregate(value ~ currency, fx_multi, function(x) c(first = x[1], latest = x[length(x)]))
#>   currency value.first value.latest
#> 1      GBP   0.8587309    0.8353171
#> 2      JPY 159.4581818  175.9100000
#> 3      USD   1.0905136    1.1063524
```

### 3. Is eurozone inflation back to 2%?

``` r

hicp <- ecb_hicp(from = "2020")
tail(hicp, 3)
#>          date country value
#> 81 2026-09-01      U2   3.8
#> 82 2026-10-01      U2   4.0
#> 83 2026-11-01      U2   3.7

# Countries side by side
hicp_countries <- ecb_hicp(c("DE", "FR", "IT", "ES"), from = "2024")
latest <- subset(hicp_countries, date == max(date))
print(latest, row.names = FALSE)
#>        date country value
#>  2026-11-01      DE   2.7
#>  2026-11-01      ES   4.1
#>  2026-11-01      FR   3.1
#>  2026-11-01      IT   5.6
```

### 4. What do borrowers pay?

These are the ECB’s cost-of-borrowing indicators, the figures in its
monthly press release.

``` r

mortgages <- ecb_mortgage_rates(from = "2020")
companies <- ecb_lending_rates(from = "2020")
tail(merge(mortgages, companies, by = c("date", "country"), suffixes = c("_mortgage", "_company")), 3)
#>          date country value_mortgage value_company
#> 80 2026-08-01      U2           3.60          3.77
#> 81 2026-09-01      U2           3.62          3.90
#> 82 2026-10-01      U2           3.71          3.91
```

### 5. What is the 10-year government bond yield?

``` r

yields <- ecb_yield_curve(c("2Y", "10Y"), from = "2024")
subset(yields, date == max(date))
#>            date tenor    value
#> 761  2026-12-23    2Y 3.026665
#> 1522 2026-12-23   10Y 3.295330
```

These are zero-coupon spot rates from the ECB’s fitted curve for bonds
rated AAA. A quoted yield to maturity is slightly different.

### 6. Access any ECB dataset directly

``` r

flows <- list_ecb_dataflows()
nrow(flows)
#> [1] 106
flows[grepl("lending|interest", flows$name, ignore.case = TRUE), ]
#>    dataflow_id                           name
#> 4          BLS Bank Lending Survey Statistics
#> 43         IRS       Interest rate statistics
#> 48         MIR   MFI Interest Rate Statistics
#> 81         RIR          Retail Interest Rates
```

[`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md)
fetches any of them by dataflow and key. The page of each series at
[data.ecb.europa.eu](https://data.ecb.europa.eu) shows its key.

``` r

# M3, seasonally adjusted
m3 <- ecb_get("BSI", "M.U2.Y.V.M30.X.1.U2.2300.Z01.E", from = "2024")
tail(m3[c("KEY", "TIME_PERIOD", "OBS_VALUE")], 3)
#>                                   KEY TIME_PERIOD OBS_VALUE
#> 32 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E  2026-08-01  17661800
#> 33 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E  2026-09-01  17717521
#> 34 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E  2026-10-01  17764067
```

------------------------------------------------------------------------

## Caching

Data is cached locally in `tools::R_user_dir("readecb", "cache")` on
first download. Subsequent calls with the same parameters return from
the cache for 24 hours, after which the series is fetched again so that
new releases and revisions come through. Set
`options(readecb.cache_ttl = 168)` to keep cached data for a week, or
any other number of hours.

To force a fresh download, pass `cache = FALSE`. To clear the entire
cache, call
[`clear_cache()`](https://charlescoverdale.github.io/readecb/reference/clear_cache.md).

------------------------------------------------------------------------

## Related packages

| Package | Description |
|----|----|
| [`boe`](https://github.com/charlescoverdale/boe) | Bank of England data (peer central bank) |
| [`fred`](https://github.com/charlescoverdale/fred) | US Federal Reserve (FRED) data |
| [`readoecd`](https://github.com/charlescoverdale/readoecd) | OECD international data |
| [`yieldcurves`](https://github.com/charlescoverdale/yieldcurves) | Yield curve fitting (Nelson-Siegel, Svensson) |
| [`mpshock`](https://github.com/charlescoverdale/mpshock) | Monetary policy shock series |
| [`inflationkit`](https://github.com/charlescoverdale/inflationkit) | Inflation analysis (decomposition, persistence, Phillips curve) |
| [`nowcast`](https://github.com/charlescoverdale/nowcast) | Economic nowcasting (bridge equations) |
| [`readimf`](https://github.com/charlescoverdale/readimf) | IMF data (IFS, WEO, COFER, Direction of Trade) |

------------------------------------------------------------------------

## Issues

Please report bugs or requests at
<https://github.com/charlescoverdale/readecb/issues>.

## Keywords

European Central Bank, ECB, euro area, interest rates, EURIBOR, ESTR,
HICP, inflation, exchange rates, yield curve, money supply, GDP,
unemployment, government debt, monetary policy, R package
