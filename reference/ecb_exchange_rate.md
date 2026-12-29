# Exchange rates of the euro

How much of a currency one euro buys: the ECB's reference rate of each
trading day, or the average of each month, since January 1999. Some
currencies start in 2000. The ECB publishes the rates for information,
and strongly discourages using them for transactions.

## Usage

``` r
ecb_exchange_rate(
  currency = "USD",
  frequency = c("monthly", "daily"),
  from = NULL,
  to = NULL,
  cache = TRUE
)
```

## Arguments

- currency:

  One or more three-letter codes, such as `"USD"` (the default) or
  `"GBP"`. They are listed below.

- frequency:

  `"monthly"` (the default) or `"daily"`.

- from, to:

  First and last period: a year (`"2024"`), quarter (`"2024-Q1"`), month
  (`"2024-03"`) or day (`"2024-03-15"`), or a `Date`. Both ends are
  included: for a monthly series, a day stands for the month it is in,
  and the same goes for weeks, quarters, half-years and years. The
  default, `NULL`, is everything there is.

- cache:

  Use a copy saved in the last 24 hours, if there is one? `FALSE`
  downloads again and saves nothing.

## Value

A data frame with the columns `date` (for monthly averages, the first
day of the month), `currency` and `value`: units of the currency for one
euro. There are no rates at weekends and on days when the ECB is closed.

## Details

The ECB's own names for the series of the US dollar:

- [EXR.M.USD.EUR.SP00.A](https://data.ecb.europa.eu/data/datasets/EXR/EXR.M.USD.EUR.SP00.A):
  "US dollar/Euro ECB reference exchange rate"

- [EXR.D.USD.EUR.SP00.A](https://data.ecb.europa.eu/data/datasets/EXR/EXR.D.USD.EUR.SP00.A):
  "US dollar/Euro ECB reference exchange rate"

## Currencies

Australian dollar (AUD), Brazilian real (BRL), Canadian dollar (CAD),
Swiss franc (CHF), Chinese yuan renminbi (CNY), Czech koruna (CZK),
Danish krone (DKK), Pound sterling (GBP), Hong Kong dollar (HKD),
Hungarian forint (HUF), Indonesian rupiah (IDR), Israeli shekel (ILS),
Indian rupee (INR), Icelandic krona (ISK), Japanese yen (JPY), South
Korean won (KRW), Mexican peso (MXN), Malaysian ringgit (MYR), Norwegian
krone (NOK), New Zealand dollar (NZD), Philippine peso (PHP), Polish
zloty (PLN), Romanian leu (RON), Swedish krona (SEK), Singapore dollar
(SGD), Thai baht (THB), Turkish lira (TRY), US dollar (USD), South
African rand (ZAR).

These have ended, or the ECB no longer publishes them. The month is the
last one with an average: Argentine peso (October 2020, ARS), Bulgarian
lev (December 2025, BGN), Cyprus pound (December 2007, CYP), Algerian
dinar (October 2020, DZD), Estonian kroon (December 2010, EEK), Greek
drachma (December 2000, GRD), Croatian kuna (December 2022, HRK),
Lithuanian litas (December 2014, LTL), Latvian lats (December 2013,
LVL), Moroccan dirham (October 2020, MAD), Maltese lira (December 2007,
MTL), Russian rouble (February 2022, RUB), Slovenian tolar (December
2006, SIT), Slovak koruna (December 2008, SKK), New Taiwan dollar
(October 2020, TWD).

The ECB calls its rates for ARS, DZD, MAD and TWD indicative, not
reference rates. It had none for the Icelandic krona from 4 December
2008 to 31 January 2018.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try(ecb_exchange_rate(c("USD", "GBP"), from = "2024"))
#> Downloading from the European Central Bank.
#>          date currency     value
#> 1  2024-01-01      GBP 0.8587309
#> 2  2024-02-01      GBP 0.8546624
#> 3  2024-03-01      GBP 0.8552375
#> 4  2024-04-01      GBP 0.8565767
#> 5  2024-05-01      GBP 0.8556405
#> 6  2024-06-01      GBP 0.8464315
#> 7  2024-07-01      GBP 0.8433178
#> 8  2024-08-01      GBP 0.8515036
#> 9  2024-09-01      GBP 0.8402124
#> 10 2024-10-01      GBP 0.8349587
#> 11 2024-11-01      GBP 0.8337876
#> 12 2024-12-01      GBP 0.8280420
#> 13 2025-01-01      GBP 0.8390809
#> 14 2025-02-01      GBP 0.8307100
#> 15 2025-03-01      GBP 0.8370252
#> 16 2025-04-01      GBP 0.8537865
#> 17 2025-05-01      GBP 0.8434952
#> 18 2025-06-01      GBP 0.8498095
#> 19 2025-07-01      GBP 0.8646870
#> 20 2025-08-01      GBP 0.8652762
#> 21 2025-09-01      GBP 0.8689455
#> 22 2025-10-01      GBP 0.8715522
#> 23 2025-11-01      GBP 0.8799650
#> 24 2025-12-01      GBP 0.8750000
#> 25 2026-01-01      GBP 0.8682810
#> 26 2026-02-01      GBP 0.8703150
#> 27 2026-03-01      GBP 0.8663109
#> 28 2026-04-01      GBP 0.8693330
#> 29 2026-05-01      GBP 0.8656480
#> 30 2026-06-01      GBP 0.8637200
#> 31 2026-07-01      GBP 0.8539152
#> 32 2026-08-01      GBP 0.8560557
#> 33 2026-09-01      GBP 0.8581250
#> 34 2026-10-01      GBP 0.8428214
#> 35 2026-11-01      GBP 0.8353171
#> 36 2024-01-01      USD 1.0905136
#> 37 2024-02-01      USD 1.0794714
#> 38 2024-03-01      USD 1.0872200
#> 39 2024-04-01      USD 1.0727762
#> 40 2024-05-01      USD 1.0812227
#> 41 2024-06-01      USD 1.0759000
#> 42 2024-07-01      USD 1.0844087
#> 43 2024-08-01      USD 1.1012182
#> 44 2024-09-01      USD 1.1106000
#> 45 2024-10-01      USD 1.0904348
#> 46 2024-11-01      USD 1.0630143
#> 47 2024-12-01      USD 1.0478750
#> 48 2025-01-01      USD 1.0353727
#> 49 2025-02-01      USD 1.0412500
#> 50 2025-03-01      USD 1.0806810
#> 51 2025-04-01      USD 1.1213950
#> 52 2025-05-01      USD 1.1278048
#> 53 2025-06-01      USD 1.1516190
#> 54 2025-07-01      USD 1.1676870
#> 55 2025-08-01      USD 1.1631429
#> 56 2025-09-01      USD 1.1732227
#> 57 2025-10-01      USD 1.1630435
#> 58 2025-11-01      USD 1.1560200
#> 59 2025-12-01      USD 1.1708714
#> 60 2026-01-01      USD 1.1738238
#> 61 2026-02-01      USD 1.1823950
#> 62 2026-03-01      USD 1.1558318
#> 63 2026-04-01      USD 1.1706400
#> 64 2026-05-01      USD 1.1673200
#> 65 2026-06-01      USD 1.1518000
#> 66 2026-07-01      USD 1.1417478
#> 67 2026-08-01      USD 1.1593095
#> 68 2026-09-01      USD 1.1513227
#> 69 2026-10-01      USD 1.1201591
#> 70 2026-11-01      USD 1.1063524
options(op)
# }
```
