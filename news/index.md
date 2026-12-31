# Changelog

## readecb (development version)

### Cut to twelve functions

The package had 16 functions. Three of the four that went passed on
figures that Eurostat makes and the ECB repeats, and one was a list that
is now a help page. What stays has one table of series keys and one way
to download, so that it is quick to repair when the ECB moves a series.

| Removed | Use instead |
|----|----|
| `ecb_gdp()` | `ecb_get("MNA", "Q.Y.I10.W2.S1.S1.B.B1GQ._Z._Z._Z.EUR.LR.N")`, or Eurostat’s table `namq_10_gdp` |
| `ecb_unemployment()` | `ecb_get("LFSI", "M.I10.S.UNEHRT.TOTAL0.15_74.T")`, or Eurostat’s table `une_rt_m` |
| `ecb_government_debt()` | `ecb_get("GFS", "A.N.I10.W0.S13.S1.C.L.LE.GD.T._Z.XDC_R_B1GQ._T.F.V.N._T")`, or Eurostat’s table `gov_10dd_edpt1` |
| `list_exchange_rates()` | [`?ecb_exchange_rate`](https://charlescoverdale.github.io/readecb/reference/ecb_exchange_rate.md) lists the currencies, and the last month of those that have ended |

The dates are in the column `TIME_PERIOD` and the figures in
`OBS_VALUE`. `I10` is the ECB’s code for the 21 countries that use the
euro now, in every year.

### If you used a removed function

- `list_exchange_rates()` in version 0.1.5 left out 12 currencies that
  have ended, such as the Greek drachma and the Lithuanian litas, and
  [`ecb_exchange_rate()`](https://charlescoverdale.github.io/readecb/reference/ecb_exchange_rate.md)
  refused them.

### A growth rate in the help

The help of
[`ecb_money_supply()`](https://charlescoverdale.github.io/readecb/reference/ecb_money_supply.md)
said that the amounts of M3 grew by 4.0 per cent in the year to October
2026. That is the growth of the seasonally adjusted series. The amounts
that the function gives grew by 4.1.

### Corrections: results change

Results from version 0.1.5 that use any of these should be run again.

- **A day as `to` dropped the last month of monthly series.** The ECB
  sends a month only if all of it is in the range, and the results write
  March 2026 as `2026-03-01`. So `ecb_hicp(to = "2026-03-01")` ended in
  February, without a word, though the help said that both ends are
  included. A day now stands for the month, quarter or year it is in.
  The same goes for weeks and half-years in
  [`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md).
  The ECB also left out a week that runs from one year into the next,
  both for the old year and for the new. It now comes with the year that
  its Monday is in.

- **[`ecb_lending_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_lending_rates.md)
  returned the wrong series.** It gave the rate on consumer loans to
  households at a variable rate or fixed for up to a year, not what
  companies pay: 7.15 per cent for October 2026, where the ECB’s figure
  for companies is 3.91. It now returns the ECB’s cost of borrowing for
  corporations, as its help always said.

- [`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md)
  gave `NA` for every name.

- [`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md)
  changed some of the ECB’s codes. The code `000000` became `0`, and a
  column holding only `F` became `FALSE`. All columns are now text apart
  from the date and the figure.

- [`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md)
  returned `NA` as the date of weekly and half-yearly series. They now
  have the first day of the week or half-year.

- [`ecb_hicp()`](https://charlescoverdale.github.io/readecb/reference/ecb_hicp.md)
  returned rows without a figure for the years before a country’s index
  starts: 71 for the euro area, from January 1991 to November 1996. They
  are gone.

- `ecb_hicp(measure = "monthly_rate")` left out the first month asked
  for, so a request for one month returned an empty table. It now looks
  at the month before.

- [`ecb_euribor()`](https://charlescoverdale.github.io/readecb/reference/ecb_euribor.md)
  and
  [`ecb_yield_curve()`](https://charlescoverdale.github.io/readecb/reference/ecb_yield_curve.md)
  return maturities from short to long. They used to be in alphabetical
  order, with `"10Y"` before `"2Y"`.

- A request with nothing in its range returns an empty table with a
  warning. It used to stop with “Can’t retrieve empty body”.

### Fixes

- [`ecb_yield_curve()`](https://charlescoverdale.github.io/readecb/reference/ecb_yield_curve.md)
  takes any maturity in months, such as `"18M"` or `"48M"`, and returns
  it under the ECB’s name, `"1Y6M"` or `"4Y"`.

- When the ECB’s website is down or has changed, functions that download
  use the saved copy with a warning that gives its date. If there is
  none, they stop with one message that says what failed and where. A
  failed download no longer leaves a damaged file behind.

- Every reply is checked before it is saved: its layout, dates and
  figures, and that every series in it was asked for.

- The help page of each function gives the ECB’s own name for the
  series, a link to it, and which countries the euro area figure covers.

- If the ECB has nothing for one of several countries, currencies or
  maturities, there is a warning that names it. It used to be left out
  without a word.

- Every wrong argument stops at once with its name and what is allowed.
  A date such as `"01/02/2024"` used to go to the ECB as it was, and
  `ecb_euribor("2M")` stopped with an error about plurals.

- [`ecb_mortgage_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_mortgage_rates.md)
  and
  [`ecb_lending_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_lending_rates.md)
  take several countries, in upper or lower case, as
  [`ecb_hicp()`](https://charlescoverdale.github.io/readecb/reference/ecb_hicp.md)
  does.

- When the ECB refuses a key, the error passes on its reason.

- Two different requests could share a saved file, so that one returned
  the data of the other.

- Requests no longer hang for ever when the ECB stops answering, and are
  spaced out: five at once at most, and then one every two seconds. The
  first 30 used to go out at once, which could make the ECB block the
  connection for a while.

- [`clear_cache()`](https://charlescoverdale.github.io/readecb/reference/clear_cache.md)
  deletes only files that readecb saved. If
  `options(readecb.cache_dir = )` pointed at a folder with your own work
  in it, it deleted everything there. The usual folder was never
  affected.

- readecb now needs httr2 1.2.2 or later, and rlang, which its error
  messages always used.

## readecb 0.1.5

CRAN release: 2026-11-01

Data-correctness release. Bulgaria joined the euro on 1 January 2026,
and the ECB moved several euro area series to new codes. Three functions
kept returning data, so nothing failed, but the data stopped updating.

### HICP moved to a new dataflow

When Eurostat moved the HICP to the ECOICOP 2 classification, the ECB
published it in a new `HICP` dataflow (data provider `4D0`) and froze
the old `ICP` dataflow at December 2025.
[`ecb_hicp()`](https://charlescoverdale.github.io/readecb/reference/ecb_hicp.md)
therefore reported euro area inflation of 1.9% (December 2025) as the
latest figure when it was 3.8% (September 2026). It now reads the `HICP`
dataflow. Index levels are on the new base, 2025 = 100.

`measure = "monthly_rate"` never returned data: the ECB publishes no
month-on-month HICP series in either dataflow, so the request was a 404.
It is now computed from the index, within each country, and is `NA`
across a gap in the index rather than spanning two months.

### Euro area aggregates use the 21-member composition

`ecb_gdp()`, `ecb_government_debt()` and `ecb_unemployment()` requested
the euro area 20 aggregate (`I9`), which the ECB stopped extending after
Bulgaria’s accession: `ecb_gdp()` ended at 2026 Q1 while Q2 and Q3 were
published. They now request the current composition (`I10`), which is
back-calculated over the full history.

### Cached data now expires

The cache never expired: once a series had been downloaded, the same
call returned that copy indefinitely, missing every later release and
revision. Cached responses, and the dataflow list behind
[`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md),
are now re-fetched after 24 hours. Set
`options(readecb.cache_ttl = <hours>)` to change this.

### Tests

Live tests check that the euro area HICP and GDP series are recent, so a
series that silently stops updating fails the suite rather than passing.

## readecb 0.1.4

CRAN release: 2026-09-09

### A rate-limited or unavailable portal no longer reports as a bad query

`ecb_fetch()` aborted with “Invalid query. Check the dataflow and key”
whenever the response body was HTML. That was never the right diagnosis:
an unknown dataflow or series key returns HTTP 404 with
`application/problem+json`, which is handled separately. HTML means the
request never reached the data service at all, which in practice is the
portal’s rate limiter, a gateway timeout, or maintenance.

The effect was that a user whose key was perfectly correct got told to
go and check it. The message now distinguishes rate limiting (HTTP 400
with an HTML body, which is how the portal signals it) from a service
that is temporarily unavailable, and says in both cases that the key is
probably fine.

### Transient server errors are retried

`is_transient` only recognised the rate-limit signal. Supplying it
replaced httr2’s default, which silently stopped 429 and 5xx from being
retried at all, so a gateway timeout failed on first sight. Those are
now retried, and the total retry wait is capped with `max_seconds` so a
refused host costs seconds rather than half a minute.

### Tests skip rather than fail when the portal is down

The ECB Data Portal intermittently returns 504s, taking about 30 seconds
to do so. The network tests now skip on exactly the conditions the
package classifies as transient, via a new `expect_ecb()` helper. A real
bug still fails: this only skips server-side conditions, so the suite
stays a useful signal instead of going red whenever the upstream service
has a wobble.

## readecb 0.1.3

### Examples now fail gracefully when the ECB Data Portal is unreachable

Every `\donttest{}` example that reaches the ECB Data Portal is wrapped
in [`try()`](https://rdrr.io/r/base/try.html). 14 blocks were affected.
CRAN runs these in its additional-issues donttest check, on build
machines the upstream host routinely refuses or rate-limits, and an
example that could not reach it was an ERROR rather than a printed
condition. The `options(op)` cache restore stays outside the
[`try()`](https://rdrr.io/r/base/try.html) so it runs either way.

This is the CRAN Repository Policy requirement that a package using an
internet resource fail gracefully when the resource is unavailable. It
is the rule obr was archived under on 2026-08-22.

- `ecb_fetch()` now checks for empty API responses and throws an
  informative error instead of returning a malformed data frame.
- [`ecb_exchange_rate()`](https://charlescoverdale.github.io/readecb/reference/ecb_exchange_rate.md)
  now validates currency codes upfront, with a helpful error pointing to
  `list_exchange_rates()`.
- [`ecb_hicp()`](https://charlescoverdale.github.io/readecb/reference/ecb_hicp.md)
  now validates the `country` argument is a non-empty character vector.

## readecb 0.1.2

CRAN release: 2026-03-19

- Removed non-existent pkgdown URL from DESCRIPTION.

## readecb 0.1.1

- Examples now cache to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) instead of the
  user’s home directory, fixing CRAN policy compliance for `\donttest`
  examples.
- Cache directory is now configurable via
  `options(readecb.cache_dir = ...)`.

## readecb 0.1.0

- Initial release.
- [`ecb_policy_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_policy_rates.md),
  [`ecb_estr()`](https://charlescoverdale.github.io/readecb/reference/ecb_estr.md),
  [`ecb_mortgage_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_mortgage_rates.md),
  [`ecb_lending_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_lending_rates.md)
  for ECB interest rate data.
- [`ecb_euribor()`](https://charlescoverdale.github.io/readecb/reference/ecb_euribor.md)
  for EURIBOR interbank lending rates at 1M, 3M, 6M, and 12M tenors.
- [`ecb_hicp()`](https://charlescoverdale.github.io/readecb/reference/ecb_hicp.md)
  for harmonised consumer price inflation.
- [`ecb_exchange_rate()`](https://charlescoverdale.github.io/readecb/reference/ecb_exchange_rate.md)
  and `list_exchange_rates()` for euro reference exchange rates.
- [`ecb_yield_curve()`](https://charlescoverdale.github.io/readecb/reference/ecb_yield_curve.md)
  for euro area government bond yields.
- [`ecb_money_supply()`](https://charlescoverdale.github.io/readecb/reference/ecb_money_supply.md)
  for M1, M2, M3 monetary aggregates.
- `ecb_gdp()` for quarterly euro area real GDP.
- `ecb_unemployment()` for the monthly euro area unemployment rate.
- `ecb_government_debt()` for the annual government debt-to-GDP ratio.
- [`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md)
  and
  [`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md)
  for direct access to any ECB dataflow.
- [`clear_cache()`](https://charlescoverdale.github.io/readecb/reference/clear_cache.md)
  to remove locally cached files.
- Data sourced from the ECB Data Portal API
  <https://data.ecb.europa.eu>.
