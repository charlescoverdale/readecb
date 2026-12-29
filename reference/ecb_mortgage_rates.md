# What a new mortgage costs

The average rate that households pay on new loans to buy a home,
whatever the length of the fix. It is the ECB's "composite
cost-of-borrowing indicator" for house purchase: the rates on each kind
of loan, weighted by the amounts lent over the last 24 months. For what
companies pay, use
[`ecb_lending_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_lending_rates.md).

## Usage

``` r
ecb_mortgage_rates(country = "U2", from = NULL, to = NULL, cache = TRUE)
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

- [MIR.M.U2.B.A2C.AM.R.A.2250.EUR.N](https://data.ecb.europa.eu/data/datasets/MIR/MIR.M.U2.B.A2C.AM.R.A.2250.EUR.N):
  "Cost of borrowing for households for house purchase"

It labels the area "Euro area (changing composition)", which means the
countries that used the euro at the time: 21 since Bulgaria joined on 1
January 2026.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try(ecb_mortgage_rates(c("U2", "DE", "FR"), from = "2024"))
#> Downloading from the European Central Bank.
#>           date country value
#> 1   2024-01-01      DE  3.86
#> 2   2024-02-01      DE  3.89
#> 3   2024-03-01      DE  3.87
#> 4   2024-04-01      DE  3.91
#> 5   2024-05-01      DE  3.95
#> 6   2024-06-01      DE  3.98
#> 7   2024-07-01      DE  3.96
#> 8   2024-08-01      DE  3.89
#> 9   2024-09-01      DE  3.78
#> 10  2024-10-01      DE  3.69
#> 11  2024-11-01      DE  3.63
#> 12  2024-12-01      DE  3.57
#> 13  2025-01-01      DE  3.54
#> 14  2025-02-01      DE  3.59
#> 15  2025-03-01      DE  3.61
#> 16  2025-04-01      DE  3.69
#> 17  2025-05-01      DE  3.67
#> 18  2025-06-01      DE  3.68
#> 19  2025-07-01      DE  3.68
#> 20  2025-08-01      DE  3.71
#> 21  2025-09-01      DE  3.75
#> 22  2025-10-01      DE  3.71
#> 23  2025-11-01      DE  3.70
#> 24  2025-12-01      DE  3.71
#> 25  2026-01-01      DE  3.76
#> 26  2026-02-01      DE  3.77
#> 27  2026-03-01      DE  3.72
#> 28  2026-04-01      DE  3.84
#> 29  2026-05-01      DE  3.93
#> 30  2026-06-01      DE  3.95
#> 31  2026-07-01      DE  3.93
#> 32  2026-08-01      DE  4.00
#> 33  2026-09-01      DE  4.09
#> 34  2026-10-01      DE  4.26
#> 35  2024-01-01      FR  3.59
#> 36  2024-02-01      FR  3.51
#> 37  2024-03-01      FR  3.50
#> 38  2024-04-01      FR  3.49
#> 39  2024-05-01      FR  3.48
#> 40  2024-06-01      FR  3.43
#> 41  2024-07-01      FR  3.40
#> 42  2024-08-01      FR  3.37
#> 43  2024-09-01      FR  3.33
#> 44  2024-10-01      FR  3.27
#> 45  2024-11-01      FR  3.17
#> 46  2024-12-01      FR  3.14
#> 47  2025-01-01      FR  3.11
#> 48  2025-02-01      FR  3.01
#> 49  2025-03-01      FR  3.05
#> 50  2025-04-01      FR  3.03
#> 51  2025-05-01      FR  3.02
#> 52  2025-06-01      FR  3.01
#> 53  2025-07-01      FR  3.01
#> 54  2025-08-01      FR  3.01
#> 55  2025-09-01      FR  2.99
#> 56  2025-10-01      FR  2.99
#> 57  2025-11-01      FR  3.00
#> 58  2025-12-01      FR  2.99
#> 59  2026-01-01      FR  3.05
#> 60  2026-02-01      FR  3.10
#> 61  2026-03-01      FR  3.10
#> 62  2026-04-01      FR  3.11
#> 63  2026-05-01      FR  3.10
#> 64  2026-06-01      FR  3.16
#> 65  2026-07-01      FR  3.18
#> 66  2026-08-01      FR  3.20
#> 67  2026-09-01      FR  3.19
#> 68  2026-10-01      FR  3.23
#> 69  2024-01-01      U2  3.87
#> 70  2024-02-01      U2  3.84
#> 71  2024-03-01      U2  3.80
#> 72  2024-04-01      U2  3.81
#> 73  2024-05-01      U2  3.81
#> 74  2024-06-01      U2  3.78
#> 75  2024-07-01      U2  3.75
#> 76  2024-08-01      U2  3.73
#> 77  2024-09-01      U2  3.64
#> 78  2024-10-01      U2  3.55
#> 79  2024-11-01      U2  3.47
#> 80  2024-12-01      U2  3.39
#> 81  2025-01-01      U2  3.25
#> 82  2025-02-01      U2  3.33
#> 83  2025-03-01      U2  3.32
#> 84  2025-04-01      U2  3.27
#> 85  2025-05-01      U2  3.30
#> 86  2025-06-01      U2  3.30
#> 87  2025-07-01      U2  3.28
#> 88  2025-08-01      U2  3.31
#> 89  2025-09-01      U2  3.31
#> 90  2025-10-01      U2  3.31
#> 91  2025-11-01      U2  3.30
#> 92  2025-12-01      U2  3.32
#> 93  2026-01-01      U2  3.35
#> 94  2026-02-01      U2  3.37
#> 95  2026-03-01      U2  3.35
#> 96  2026-04-01      U2  3.44
#> 97  2026-05-01      U2  3.48
#> 98  2026-06-01      U2  3.51
#> 99  2026-07-01      U2  3.54
#> 100 2026-08-01      U2  3.60
#> 101 2026-09-01      U2  3.62
#> 102 2026-10-01      U2  3.71
options(op)
# }
```
