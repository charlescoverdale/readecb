# Euro exchange rates

Returns the ECB's exchange rates for one or more currencies against the
euro: the average of the month, or the rate at 14:15 Central European
Time on each trading day.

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

  Character vector of ISO 4217 currency codes (e.g. `"USD"`, `"GBP"`).
  Use
  [`list_exchange_rates()`](https://charlescoverdale.github.io/readecb/reference/list_exchange_rates.md)
  to see available currencies.

- frequency:

  One of `"monthly"` (default) or `"daily"`.

- from, to:

  Optional first and last period: a year (`"2024"`), quarter
  (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a
  `Date`. Both ends are included.

- cache:

  Logical. Use cached data if available (default `TRUE`).

## Value

A data frame with columns:

- date:

  Date.

- currency:

  Character. ISO currency code.

- value:

  Numeric. Units of foreign currency per euro.

## Details

Some currencies have ended, or are no longer quoted.
[`list_exchange_rates()`](https://charlescoverdale.github.io/readecb/reference/list_exchange_rates.md)
gives the last month of each.

## See also

Other exchange rates:
[`list_exchange_rates()`](https://charlescoverdale.github.io/readecb/reference/list_exchange_rates.md)

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try({
  ecb_exchange_rate("USD", from = "2024-01")
  ecb_exchange_rate(c("USD", "GBP", "JPY"), from = "2024-01")
})
#> ℹ Fetching ECB exchange rates
#> ✔ Fetching ECB exchange rates [364ms]
#> 
#> ℹ Fetching ECB exchange rates
#> ✔ Fetching ECB exchange rates [354ms]
#> 
#>           date currency       value
#> 1   2024-01-01      GBP   0.8587309
#> 2   2024-02-01      GBP   0.8546624
#> 3   2024-03-01      GBP   0.8552375
#> 4   2024-04-01      GBP   0.8565767
#> 5   2024-05-01      GBP   0.8556405
#> 6   2024-06-01      GBP   0.8464315
#> 7   2024-07-01      GBP   0.8433178
#> 8   2024-08-01      GBP   0.8515036
#> 9   2024-09-01      GBP   0.8402124
#> 10  2024-10-01      GBP   0.8349587
#> 11  2024-11-01      GBP   0.8337876
#> 12  2024-12-01      GBP   0.8280420
#> 13  2025-01-01      GBP   0.8390809
#> 14  2025-02-01      GBP   0.8307100
#> 15  2025-03-01      GBP   0.8370252
#> 16  2025-04-01      GBP   0.8537865
#> 17  2025-05-01      GBP   0.8434952
#> 18  2025-06-01      GBP   0.8498095
#> 19  2025-07-01      GBP   0.8646870
#> 20  2025-08-01      GBP   0.8652762
#> 21  2025-09-01      GBP   0.8689455
#> 22  2025-10-01      GBP   0.8715522
#> 23  2025-11-01      GBP   0.8799650
#> 24  2025-12-01      GBP   0.8750000
#> 25  2026-01-01      GBP   0.8682810
#> 26  2026-02-01      GBP   0.8703150
#> 27  2026-03-01      GBP   0.8663109
#> 28  2026-04-01      GBP   0.8693330
#> 29  2026-05-01      GBP   0.8656480
#> 30  2026-06-01      GBP   0.8637200
#> 31  2026-07-01      GBP   0.8539152
#> 32  2026-08-01      GBP   0.8560557
#> 33  2026-09-01      GBP   0.8581250
#> 34  2026-10-01      GBP   0.8428214
#> 35  2026-11-01      GBP   0.8353171
#> 36  2024-01-01      JPY 159.4581818
#> 37  2024-02-01      JPY 161.3771429
#> 38  2024-03-01      JPY 162.7725000
#> 39  2024-04-01      JPY 165.0295238
#> 40  2024-05-01      JPY 168.5363636
#> 41  2024-06-01      JPY 169.8130000
#> 42  2024-07-01      JPY 171.1708696
#> 43  2024-08-01      JPY 161.0554545
#> 44  2024-09-01      JPY 159.0809524
#> 45  2024-10-01      JPY 163.1969565
#> 46  2024-11-01      JPY 163.2338095
#> 47  2024-12-01      JPY 161.0835000
#> 48  2025-01-01      JPY 161.9213636
#> 49  2025-02-01      JPY 158.0870000
#> 50  2025-03-01      JPY 161.1666667
#> 51  2025-04-01      JPY 161.6705000
#> 52  2025-05-01      JPY 163.1442857
#> 53  2025-06-01      JPY 166.5233333
#> 54  2025-07-01      JPY 171.5313043
#> 55  2025-08-01      JPY 171.7895238
#> 56  2025-09-01      JPY 173.5486364
#> 57  2025-10-01      JPY 176.1526087
#> 58  2025-11-01      JPY 179.3160000
#> 59  2025-12-01      JPY 182.4971429
#> 60  2026-01-01      JPY 183.9385714
#> 61  2026-02-01      JPY 183.4515000
#> 62  2026-03-01      JPY 183.3990909
#> 63  2026-04-01      JPY 186.2060000
#> 64  2026-05-01      JPY 184.7095000
#> 65  2026-06-01      JPY 185.1140909
#> 66  2026-07-01      JPY 185.5391304
#> 67  2026-08-01      JPY 184.1019048
#> 68  2026-09-01      JPY 180.0440909
#> 69  2026-10-01      JPY 176.9113636
#> 70  2026-11-01      JPY 175.9100000
#> 71  2024-01-01      USD   1.0905136
#> 72  2024-02-01      USD   1.0794714
#> 73  2024-03-01      USD   1.0872200
#> 74  2024-04-01      USD   1.0727762
#> 75  2024-05-01      USD   1.0812227
#> 76  2024-06-01      USD   1.0759000
#> 77  2024-07-01      USD   1.0844087
#> 78  2024-08-01      USD   1.1012182
#> 79  2024-09-01      USD   1.1106000
#> 80  2024-10-01      USD   1.0904348
#> 81  2024-11-01      USD   1.0630143
#> 82  2024-12-01      USD   1.0478750
#> 83  2025-01-01      USD   1.0353727
#> 84  2025-02-01      USD   1.0412500
#> 85  2025-03-01      USD   1.0806810
#> 86  2025-04-01      USD   1.1213950
#> 87  2025-05-01      USD   1.1278048
#> 88  2025-06-01      USD   1.1516190
#> 89  2025-07-01      USD   1.1676870
#> 90  2025-08-01      USD   1.1631429
#> 91  2025-09-01      USD   1.1732227
#> 92  2025-10-01      USD   1.1630435
#> 93  2025-11-01      USD   1.1560200
#> 94  2025-12-01      USD   1.1708714
#> 95  2026-01-01      USD   1.1738238
#> 96  2026-02-01      USD   1.1823950
#> 97  2026-03-01      USD   1.1558318
#> 98  2026-04-01      USD   1.1706400
#> 99  2026-05-01      USD   1.1673200
#> 100 2026-06-01      USD   1.1518000
#> 101 2026-07-01      USD   1.1417478
#> 102 2026-08-01      USD   1.1593095
#> 103 2026-09-01      USD   1.1513227
#> 104 2026-10-01      USD   1.1201591
#> 105 2026-11-01      USD   1.1063524
options(op)
# }
```
