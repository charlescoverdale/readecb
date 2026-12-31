# The yield curve of euro area government bonds rated AAA

The ECB fits a curve to the prices of bonds of euro area governments
with the best credit rating, for each trading day since 6 September
2004. The yields are zero-coupon spot rates, continuously compounded, so
they differ a little from the yields to maturity in the press. Bonds of
governments with a lower rating are not in it.

## Usage

``` r
ecb_yield_curve(tenor = "10Y", from = NULL, to = NULL, cache = TRUE)
```

## Arguments

- tenor:

  One or more maturities from `"3M"` to `"30Y"`, in years and months,
  such as `"6M"`, `"2Y"`, `"10Y"` (the default) or `"1Y6M"`. `"18M"` is
  the same as `"1Y6M"`, and comes back with that name, which is the
  ECB's.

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

A data frame with the columns `date`, `tenor` and `value`, in per cent a
year. Shorter maturities come first.

## Details

The ECB's own name for the ten-year rate:

- [YC.B.U2.EUR.4F.G_N_A.SV_C_YM.SR_10Y](https://data.ecb.europa.eu/data/datasets/YC/YC.B.U2.EUR.4F.G_N_A.SV_C_YM.SR_10Y):
  "AAA yield curve - 10-year spot rate"

It labels the area "Euro area (changing composition)", which means the
countries that used the euro on the day.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try(ecb_yield_curve(c("2Y", "10Y"), from = "2026-12"))
#> Downloading from the European Central Bank.
#>          date tenor    value
#> 1  2026-12-01    2Y 3.073256
#> 2  2026-12-02    2Y 3.088912
#> 3  2026-12-03    2Y 3.044148
#> 4  2026-12-04    2Y 3.013651
#> 5  2026-12-07    2Y 3.003744
#> 6  2026-12-08    2Y 2.986577
#> 7  2026-12-09    2Y 2.976374
#> 8  2026-12-10    2Y 2.974553
#> 9  2026-12-11    2Y 2.922687
#> 10 2026-12-14    2Y 2.938488
#> 11 2026-12-15    2Y 2.921397
#> 12 2026-12-16    2Y 2.867134
#> 13 2026-12-17    2Y 2.969439
#> 14 2026-12-18    2Y 2.969374
#> 15 2026-12-21    2Y 2.980911
#> 16 2026-12-22    2Y 3.000274
#> 17 2026-12-23    2Y 3.026665
#> 18 2026-12-24    2Y 3.022015
#> 19 2026-12-28    2Y 3.004994
#> 20 2026-12-29    2Y 3.025973
#> 21 2026-12-01   10Y 3.345438
#> 22 2026-12-02   10Y 3.347779
#> 23 2026-12-03   10Y 3.308939
#> 24 2026-12-04   10Y 3.265007
#> 25 2026-12-07   10Y 3.255856
#> 26 2026-12-08   10Y 3.229206
#> 27 2026-12-09   10Y 3.230202
#> 28 2026-12-10   10Y 3.200668
#> 29 2026-12-11   10Y 3.166063
#> 30 2026-12-14   10Y 3.156220
#> 31 2026-12-15   10Y 3.158853
#> 32 2026-12-16   10Y 3.152374
#> 33 2026-12-17   10Y 3.213925
#> 34 2026-12-18   10Y 3.235354
#> 35 2026-12-21   10Y 3.255836
#> 36 2026-12-22   10Y 3.279834
#> 37 2026-12-23   10Y 3.295330
#> 38 2026-12-24   10Y 3.299950
#> 39 2026-12-28   10Y 3.309415
#> 40 2026-12-29   10Y 3.338049
options(op)
# }
```
