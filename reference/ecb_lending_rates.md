# What companies pay to borrow

The average rate that companies, other than banks and other financial
firms, pay on overdrafts and on new loans of every size and length. It
is the ECB's "composite cost-of-borrowing indicator" for corporations:
the rates on each kind of loan, weighted by the amounts lent over the
last 24 months. Loans to households are not in it. For those to buy a
home, use
[`ecb_mortgage_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_mortgage_rates.md).

## Usage

``` r
ecb_lending_rates(country = "U2", from = NULL, to = NULL, cache = TRUE)
```

## Arguments

- country:

  One or more codes: `"U2"` for the euro area (the default), or a
  country that uses the euro. They are `"AT"`, `"BE"`, `"BG"`, `"CY"`,
  `"DE"`, `"EE"`, `"ES"`, `"FI"`, `"FR"`, `"GR"`, `"HR"`, `"IE"`,
  `"IT"`, `"LT"`, `"LU"`, `"LV"`, `"MT"`, `"NL"`, `"PT"`, `"SI"` and
  `"SK"`. Some start later than January 2003.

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
`country` and `value`, in per cent a year.

## Details

The ECB's own name for this series:

- [MIR.M.U2.B.A2I.AM.R.A.2240.EUR.N](https://data.ecb.europa.eu/data/datasets/MIR/MIR.M.U2.B.A2I.AM.R.A.2240.EUR.N):
  "Cost of borrowing for corporations"

It labels the area "Euro area (changing composition)", which means the
countries that used the euro at the time: 21 since Bulgaria joined on 1
January 2026.

Up to version 0.1.5 this function returned another series by mistake:
the rate on consumer loans to households at a variable rate, or fixed
for up to a year.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try(ecb_lending_rates(from = "2024"))
#> Downloading from the European Central Bank.
#>          date country value
#> 1  2024-01-01      U2  5.19
#> 2  2024-02-01      U2  5.16
#> 3  2024-03-01      U2  5.20
#> 4  2024-04-01      U2  5.20
#> 5  2024-05-01      U2  5.12
#> 6  2024-06-01      U2  5.08
#> 7  2024-07-01      U2  5.06
#> 8  2024-08-01      U2  5.01
#> 9  2024-09-01      U2  4.80
#> 10 2024-10-01      U2  4.67
#> 11 2024-11-01      U2  4.52
#> 12 2024-12-01      U2  4.36
#> 13 2025-01-01      U2  4.25
#> 14 2025-02-01      U2  4.11
#> 15 2025-03-01      U2  3.94
#> 16 2025-04-01      U2  3.80
#> 17 2025-05-01      U2  3.66
#> 18 2025-06-01      U2  3.61
#> 19 2025-07-01      U2  3.52
#> 20 2025-08-01      U2  3.46
#> 21 2025-09-01      U2  3.50
#> 22 2025-10-01      U2  3.51
#> 23 2025-11-01      U2  3.50
#> 24 2025-12-01      U2  3.57
#> 25 2026-01-01      U2  3.57
#> 26 2026-02-01      U2  3.51
#> 27 2026-03-01      U2  3.58
#> 28 2026-04-01      U2  3.62
#> 29 2026-05-01      U2  3.63
#> 30 2026-06-01      U2  3.79
#> 31 2026-07-01      U2  3.80
#> 32 2026-08-01      U2  3.77
#> 33 2026-09-01      U2  3.90
#> 34 2026-10-01      U2  3.91
options(op)
# }
```
