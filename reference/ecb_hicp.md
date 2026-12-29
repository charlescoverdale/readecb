# Inflation in the euro area and each country of the EU

The Harmonised Index of Consumer Prices (HICP), for all goods and
services. The national statistics offices and Eurostat work it out in
the same way for every country.

## Usage

``` r
ecb_hicp(
  country = "U2",
  measure = c("annual_rate", "index", "monthly_rate"),
  from = NULL,
  to = NULL,
  cache = TRUE
)
```

## Arguments

- country:

  One or more codes: `"U2"` for the euro area (the default), or a
  country of the EU, such as `"DE"`. Greece is `"GR"`.

- measure:

  One of:

  - `"annual_rate"` (the default): change on the same month a year
    before

  - `"index"`: the index itself, where the average of 2025 is 100

  - `"monthly_rate"`: change on the month before. The ECB does not have
    it, so it is worked out from the index, to one decimal place. It is
    not adjusted for the season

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
`country` and `value`: per cent, or the index.

## Details

The ECB's own names for these series:

- [HICP.M.U2.N.000000.4D0.ANR](https://data.ecb.europa.eu/data/datasets/HICP/HICP.M.U2.N.000000.4D0.ANR):
  "HICP Inflation rate - Total - Annual rate of change"

- [HICP.M.U2.N.000000.4D0.INX](https://data.ecb.europa.eu/data/datasets/HICP/HICP.M.U2.N.000000.4D0.INX):
  "HICP Inflation rate - Total - Index"

It labels the area "Euro area (Member States and Institutions of the
Euro Area) changing composition", which means the countries that used
the euro at the time: 21 since Bulgaria joined on 1 January 2026. The
euro began in 1999: the years before are for the 11 countries that
started it. For the 21 of today throughout, use `country = "I10"`. Its
index starts in December 1999 and its annual rate in December 2000.

The index starts in 1996 or later, and the annual rate a year after it.
The older dataflow `ICP` stops in December 2025 and is not used.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try(ecb_hicp(c("U2", "DE", "FR"), from = "2026"))
#> Downloading from the European Central Bank.
#>          date country value
#> 1  2026-01-01      DE   2.1
#> 2  2026-02-01      DE   2.0
#> 3  2026-03-01      DE   2.8
#> 4  2026-04-01      DE   2.9
#> 5  2026-05-01      DE   2.7
#> 6  2026-06-01      DE   2.4
#> 7  2026-07-01      DE   2.8
#> 8  2026-08-01      DE   2.9
#> 9  2026-09-01      DE   3.3
#> 10 2026-10-01      DE   2.9
#> 11 2026-11-01      DE   2.7
#> 12 2026-01-01      FR   0.4
#> 13 2026-02-01      FR   1.1
#> 14 2026-03-01      FR   2.0
#> 15 2026-04-01      FR   2.5
#> 16 2026-05-01      FR   2.8
#> 17 2026-06-01      FR   2.0
#> 18 2026-07-01      FR   2.4
#> 19 2026-08-01      FR   2.6
#> 20 2026-09-01      FR   3.4
#> 21 2026-10-01      FR   3.7
#> 22 2026-11-01      FR   3.1
#> 23 2026-01-01      U2   1.7
#> 24 2026-02-01      U2   1.9
#> 25 2026-03-01      U2   2.6
#> 26 2026-04-01      U2   3.0
#> 27 2026-05-01      U2   3.2
#> 28 2026-06-01      U2   2.8
#> 29 2026-07-01      U2   2.9
#> 30 2026-08-01      U2   3.2
#> 31 2026-09-01      U2   3.8
#> 32 2026-10-01      U2   4.0
#> 33 2026-11-01      U2   3.7
options(op)
# }
```
