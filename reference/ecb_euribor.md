# Euribor, by month

What banks pay to borrow euro without security for one to twelve months,
from other banks and large lenders: the average of each month, since
January 1994. Euribor itself was first published on 30 December 1998,
and the ECB does not say in these series where the figures before that
come from.

## Usage

``` r
ecb_euribor(tenor = "3M", from = NULL, to = NULL, cache = TRUE)
```

## Arguments

- tenor:

  One or more of `"1M"`, `"3M"` (the default), `"6M"` and `"12M"`.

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

A data frame with the columns `date` (the first day of the month),
`tenor` and `value`, in per cent a year.

## Details

Euribor belongs to the European Money Markets Institute, and the ECB
gets it from a commercial supplier, Refinitiv. The ECB's permission to
use its own statistics freely does not cover it.

The ECB's own names for these series:

- [FM.M.U2.EUR.RT.MM.EURIBOR1MD\_.HSTA](https://data.ecb.europa.eu/data/datasets/FM/FM.M.U2.EUR.RT.MM.EURIBOR1MD_.HSTA):
  "Euribor 1-month - Historical close, average of observations through
  period"

- [FM.M.U2.EUR.RT.MM.EURIBOR3MD\_.HSTA](https://data.ecb.europa.eu/data/datasets/FM/FM.M.U2.EUR.RT.MM.EURIBOR3MD_.HSTA):
  "Euribor 3-month - Historical close, average of observations through
  period"

- [FM.M.U2.EUR.RT.MM.EURIBOR6MD\_.HSTA](https://data.ecb.europa.eu/data/datasets/FM/FM.M.U2.EUR.RT.MM.EURIBOR6MD_.HSTA):
  "Euribor 6-month - Historical close, average of observations through
  period"

- [FM.M.U2.EUR.RT.MM.EURIBOR1YD\_.HSTA](https://data.ecb.europa.eu/data/datasets/FM/FM.M.U2.EUR.RT.MM.EURIBOR1YD_.HSTA):
  "Euribor 1-year - Historical close, average of observations through
  period"

It labels the area "Euro area (changing composition)". There is one rate
for the whole market, and none for single countries.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try(ecb_euribor(c("3M", "12M"), from = "2024"))
#> Downloading from the European Central Bank.
#>          date tenor    value
#> 1  2024-01-01    3M 3.925273
#> 2  2024-02-01    3M 3.923191
#> 3  2024-03-01    3M 3.923100
#> 4  2024-04-01    3M 3.885333
#> 5  2024-05-01    3M 3.812682
#> 6  2024-06-01    3M 3.724500
#> 7  2024-07-01    3M 3.684826
#> 8  2024-08-01    3M 3.547591
#> 9  2024-09-01    3M 3.433714
#> 10 2024-10-01    3M 3.166609
#> 11 2024-11-01    3M 3.006762
#> 12 2024-12-01    3M 2.824600
#> 13 2025-01-01    3M 2.704273
#> 14 2025-02-01    3M 2.524950
#> 15 2025-03-01    3M 2.442429
#> 16 2025-04-01    3M 2.249400
#> 17 2025-05-01    3M 2.087238
#> 18 2025-06-01    3M 1.983619
#> 19 2025-07-01    3M 1.986348
#> 20 2025-08-01    3M 2.021095
#> 21 2025-09-01    3M 2.027273
#> 22 2025-10-01    3M 2.034435
#> 23 2025-11-01    3M 2.041650
#> 24 2025-12-01    3M 2.048429
#> 25 2026-01-01    3M 2.027727
#> 26 2026-02-01    3M 2.011300
#> 27 2026-03-01    3M 2.109409
#> 28 2026-04-01    3M 2.175300
#> 29 2026-05-01    3M 2.226100
#> 30 2026-06-01    3M 2.339000
#> 31 2026-07-01    3M 2.425391
#> 32 2026-08-01    3M 2.513143
#> 33 2026-09-01    3M 2.635045
#> 34 2026-10-01    3M 2.634682
#> 35 2026-11-01    3M 2.787476
#> 36 2024-01-01   12M 3.609227
#> 37 2024-02-01   12M 3.670524
#> 38 2024-03-01   12M 3.717850
#> 39 2024-04-01   12M 3.703333
#> 40 2024-05-01   12M 3.680136
#> 41 2024-06-01   12M 3.649600
#> 42 2024-07-01   12M 3.525913
#> 43 2024-08-01   12M 3.166136
#> 44 2024-09-01   12M 2.936048
#> 45 2024-10-01   12M 2.691304
#> 46 2024-11-01   12M 2.505571
#> 47 2024-12-01   12M 2.436050
#> 48 2025-01-01   12M 2.525227
#> 49 2025-02-01   12M 2.406950
#> 50 2025-03-01   12M 2.398381
#> 51 2025-04-01   12M 2.143400
#> 52 2025-05-01   12M 2.080571
#> 53 2025-06-01   12M 2.080905
#> 54 2025-07-01   12M 2.079087
#> 55 2025-08-01   12M 2.113905
#> 56 2025-09-01   12M 2.171500
#> 57 2025-10-01   12M 2.187304
#> 58 2025-11-01   12M 2.216900
#> 59 2025-12-01   12M 2.267143
#> 60 2026-01-01   12M 2.245095
#> 61 2026-02-01   12M 2.220700
#> 62 2026-03-01   12M 2.565136
#> 63 2026-04-01   12M 2.746800
#> 64 2026-05-01   12M 2.804200
#> 65 2026-06-01   12M 2.797591
#> 66 2026-07-01   12M 2.855087
#> 67 2026-08-01   12M 2.953667
#> 68 2026-09-01   12M 3.247000
#> 69 2026-10-01   12M 3.238591
#> 70 2026-11-01   12M 3.313905
options(op)
# }
```
