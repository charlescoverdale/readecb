# readecb (development version)

## Bug fixes

* `ecb_lending_rates()` returned the wrong series. It gave the rate on
  consumer loans to households, not what companies pay: 7.15% for October
  2026, where the ECB's figure for companies is 3.91%. It now returns the
  ECB's cost-of-borrowing indicator for corporations, as its help always
  said. Results from earlier versions need to be replaced.

* `list_ecb_dataflows()` gave `NA` for every name, because the ECB now writes
  them in another form. Each name is now read from inside its own dataflow.

* `ecb_get()` changed some of the ECB's codes. The code `000000` became `0`,
  and a column holding only `F` became `FALSE`. All columns are now text
  apart from the date and the value.

* `ecb_get()` returned `NA` as the date of weekly and half-yearly series.
  They now have the first day of the week or half-year, and a period that
  cannot be read gives a warning.

* `ecb_mortgage_rates()` and `ecb_lending_rates()` take several countries, in
  upper or lower case, as `ecb_hicp()` does.

* If the ECB has nothing for one of several countries, currencies or
  maturities, there is now a warning that names it. Before, it was left out
  of the result in silence.

* A period with no data in it stopped with "Can't retrieve empty body". The
  error now names the series and the dates. When the ECB refuses a key, the
  error passes on its reason.

* `from` and `to` are checked. A date such as `"01/02/2024"` used to go to
  the ECB as it was.

* Two different requests could share a cache file, so that one returned the
  other's data. Each request now has its own. An interrupted or failed
  download no longer leaves a damaged file in the cache.

* The first 30 requests of a session went out at once, which could make the
  ECB block the connection for a while. There are now at most five at once,
  then one every two seconds. This needs httr2 1.2.2.

* `ecb_euribor("2M")` stopped with an error about plurals. It now lists the
  maturities.

* `clear_cache()` deletes only files that readecb downloaded. If you had
  pointed `options(readecb.cache_dir = )` at a folder that held your own
  work, it deleted everything in it, including subfolders. The default cache
  folder was never affected. The package's tests no longer clear your own
  cache.

* Requests to the ECB Data Portal now time out instead of hanging. httr2
  sets no transfer timeout, so a server that accepted the connection and
  then stalled froze the R session indefinitely: on 2026-11-17 an
  `ecb_euribor()` request hung for over 10 minutes. Every request now gives
  up if the connection takes more than 20 seconds to open or the transfer
  stalls for 60 seconds, and reports the usual "Failed to connect to the
  ECB Data Portal API" error. Slow but progressing downloads still finish.
  Set `options(readecb.timeout = <seconds>)` for a hard cap on the whole
  request. This affected every data function and `list_ecb_dataflows()`.

## Other changes

* `list_exchange_rates()` includes the 12 currencies it left out that the ECB
  still has history for, such as the Greek drachma and the Lithuanian litas,
  and `ecb_exchange_rate()` returns them. A new column, `last`, gives the last
  month of each currency that has ended.

* `ecb_euribor()` and `ecb_yield_curve()` return maturities from short to
  long. They used to be in alphabetical order, with `"10Y"` before `"2Y"`.

* The help pages now say which series are seasonally adjusted, which cover
  the current members of the euro area throughout, and that the yield curve is
  made of zero-coupon spot rates.

* The examples in the README are now the output of running them. Several of
  the figures printed there before were wrong.

# readecb 0.1.5

Data-correctness release. Bulgaria joined the euro on 1 January 2026, and
the ECB moved several euro area series to new codes. Three functions kept
returning data, so nothing failed, but the data stopped updating.

## HICP moved to a new dataflow

When Eurostat moved the HICP to the ECOICOP 2 classification, the ECB
published it in a new `HICP` dataflow (data provider `4D0`) and froze the
old `ICP` dataflow at December 2025. `ecb_hicp()` therefore reported euro
area inflation of 1.9% (December 2025) as the latest figure when it was
3.8% (September 2026). It now reads the `HICP` dataflow. Index levels are
on the new base, 2025 = 100.

`measure = "monthly_rate"` never returned data: the ECB publishes no
month-on-month HICP series in either dataflow, so the request was a 404.
It is now computed from the index, within each country, and is `NA` across
a gap in the index rather than spanning two months.

## Euro area aggregates use the 21-member composition

`ecb_gdp()`, `ecb_government_debt()` and `ecb_unemployment()` requested
the euro area 20 aggregate (`I9`), which the ECB stopped extending after
Bulgaria's accession: `ecb_gdp()` ended at 2026 Q1 while Q2 and Q3 were
published. They now request the current composition (`I10`), which is
back-calculated over the full history.

## Cached data now expires

The cache never expired: once a series had been downloaded, the same call
returned that copy indefinitely, missing every later release and revision.
Cached responses, and the dataflow list behind `list_ecb_dataflows()`,
are now re-fetched after 24 hours. Set
`options(readecb.cache_ttl = <hours>)` to change this.

## Tests

Live tests check that the euro area HICP and GDP series are recent, so a
series that silently stops updating fails the suite rather than passing.

# readecb 0.1.4

## A rate-limited or unavailable portal no longer reports as a bad query

`ecb_fetch()` aborted with "Invalid query. Check the dataflow and key"
whenever the response body was HTML. That was never the right diagnosis: an
unknown dataflow or series key returns HTTP 404 with
`application/problem+json`, which is handled separately. HTML means the
request never reached the data service at all, which in practice is the
portal's rate limiter, a gateway timeout, or maintenance.

The effect was that a user whose key was perfectly correct got told to go
and check it. The message now distinguishes rate limiting (HTTP 400 with an
HTML body, which is how the portal signals it) from a service that is
temporarily unavailable, and says in both cases that the key is probably
fine.

## Transient server errors are retried

`is_transient` only recognised the rate-limit signal. Supplying it replaced
httr2's default, which silently stopped 429 and 5xx from being retried at
all, so a gateway timeout failed on first sight. Those are now retried, and
the total retry wait is capped with `max_seconds` so a refused host costs
seconds rather than half a minute.

## Tests skip rather than fail when the portal is down

The ECB Data Portal intermittently returns 504s, taking about 30 seconds to
do so. The network tests now skip on exactly the conditions the package
classifies as transient, via a new `expect_ecb()` helper. A real bug still
fails: this only skips server-side conditions, so the suite stays a useful
signal instead of going red whenever the upstream service has a wobble.

# readecb 0.1.3

## Examples now fail gracefully when the ECB Data Portal is unreachable

Every `\donttest{}` example that reaches the ECB Data Portal is wrapped in `try()`.
14 blocks were affected. CRAN runs these in its additional-issues
donttest check, on build machines the upstream host routinely refuses or
rate-limits, and an example that could not reach it was an ERROR rather
than a printed condition. The `options(op)` cache restore stays outside the
`try()` so it runs either way.

This is the CRAN Repository Policy requirement that a package using an
internet resource fail gracefully when the resource is unavailable. It is
the rule obr was archived under on 2026-08-22.

* `ecb_fetch()` now checks for empty API responses and throws an informative
  error instead of returning a malformed data frame.
* `ecb_exchange_rate()` now validates currency codes upfront, with a helpful
  error pointing to `list_exchange_rates()`.
* `ecb_hicp()` now validates the `country` argument is a non-empty character
  vector.

# readecb 0.1.2

* Removed non-existent pkgdown URL from DESCRIPTION.

# readecb 0.1.1

* Examples now cache to `tempdir()` instead of the user's home directory,
  fixing CRAN policy compliance for `\donttest` examples.
* Cache directory is now configurable via `options(readecb.cache_dir = ...)`.

# readecb 0.1.0

* Initial release.
* `ecb_policy_rates()`, `ecb_estr()`, `ecb_mortgage_rates()`, `ecb_lending_rates()` for ECB interest rate data.
* `ecb_euribor()` for EURIBOR interbank lending rates at 1M, 3M, 6M, and 12M tenors.
* `ecb_hicp()` for harmonised consumer price inflation.
* `ecb_exchange_rate()` and `list_exchange_rates()` for euro reference exchange rates.
* `ecb_yield_curve()` for euro area government bond yields.
* `ecb_money_supply()` for M1, M2, M3 monetary aggregates.
* `ecb_gdp()` for quarterly euro area real GDP.
* `ecb_unemployment()` for the monthly euro area unemployment rate.
* `ecb_government_debt()` for the annual government debt-to-GDP ratio.
* `ecb_get()` and `list_ecb_dataflows()` for direct access to any ECB dataflow.
* `clear_cache()` to remove locally cached files.
* Data sourced from the ECB Data Portal API <https://data.ecb.europa.eu>.
