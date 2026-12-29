# The money supply of the euro area

The amount of M1, M2 or M3 at the end of each month. It is not adjusted
for the season. For M3 with the adjustment, use
`ecb_get("BSI", "M.U2.Y.V.M30.X.1.U2.2300.Z01.E")`.

## Usage

``` r
ecb_money_supply(
  aggregate = c("M3", "M2", "M1"),
  from = NULL,
  to = NULL,
  cache = TRUE
)
```

## Arguments

- aggregate:

  One of `"M3"` (the default), `"M2"` or `"M1"`.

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

A data frame with the columns `date` (the first day of the month) and
`value`, in EUR million.

## Details

Growth worked out from these amounts is not the growth that the ECB
announces. The ECB leaves out changes that do not come from
transactions, such as movements in exchange rates and reclassifications.
In October 2026 M3 was 4.0 per cent larger than a year before, and the
ECB's rate was 3.6. For that rate, use
`ecb_get("BSI", "M.U2.Y.V.M30.X.I.U2.2300.Z01.A")`, with `M10` in place
of `M30` for M1.

The ECB's own names for these series:

- [BSI.M.U2.N.V.M30.X.1.U2.2300.Z01.E](https://data.ecb.europa.eu/data/datasets/BSI/BSI.M.U2.N.V.M30.X.1.U2.2300.Z01.E):
  "Monetary aggregate M3, Stocks"

- [BSI.M.U2.N.V.M20.X.1.U2.2300.Z01.E](https://data.ecb.europa.eu/data/datasets/BSI/BSI.M.U2.N.V.M20.X.1.U2.2300.Z01.E):
  "Monetary aggregate M2, Stocks"

- [BSI.M.U2.N.V.M10.X.1.U2.2300.Z01.E](https://data.ecb.europa.eu/data/datasets/BSI/BSI.M.U2.N.V.M10.X.1.U2.2300.Z01.E):
  "Monetary aggregate M1, Stocks"

It labels the area "Euro area (changing composition)", which means the
countries that used the euro at the time. Bulgaria is in it from January
2026. The euro began in 1999, so the figures from 1980 to 1998 are for
countries that were yet to use it.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try(ecb_money_supply("M1", from = "2024"))
#> Downloading from the European Central Bank.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#>          date    value
#> 1  2024-01-01 10210376
#> 2  2024-02-01 10179908
#> 3  2024-03-01 10237934
#> 4  2024-04-01 10220341
#> 5  2024-05-01 10249964
#> 6  2024-06-01 10395992
#> 7  2024-07-01 10311968
#> 8  2024-08-01 10378642
#> 9  2024-09-01 10403982
#> 10 2024-10-01 10398713
#> 11 2024-11-01 10593957
#> 12 2024-12-01 10661714
#> 13 2025-01-01 10522746
#> 14 2025-02-01 10567931
#> 15 2025-03-01 10626309
#> 16 2025-04-01 10700174
#> 17 2025-05-01 10806146
#> 18 2025-06-01 10850376
#> 19 2025-07-01 10837827
#> 20 2025-08-01 10883122
#> 21 2025-09-01 10912091
#> 22 2025-10-01 10950826
#> 23 2025-11-01 11098390
#> 24 2025-12-01 11160239
#> 25 2026-01-01 11159049
#> 26 2026-02-01 11162667
#> 27 2026-03-01 11240515
#> 28 2026-04-01 11238537
#> 29 2026-05-01 11343092
#> 30 2026-06-01 11380962
#> 31 2026-07-01 11321233
#> 32 2026-08-01 11293916
#> 33 2026-09-01 11345152
#> 34 2026-10-01 11338170
options(op)
# }
```
