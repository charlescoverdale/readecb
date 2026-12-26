# Euro area government debt-to-GDP ratio

Returns the annual general government consolidated gross debt as a
percentage of GDP at the end of each year, from the ECB's government
finance statistics dataset (GFS). It covers the 21 countries that use
the euro now over the whole period.

## Usage

``` r
ecb_government_debt(from = NULL, to = NULL, cache = TRUE)
```

## Arguments

- from, to:

  Optional first and last period: a year (`"2024"`), quarter
  (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a
  `Date`. Both ends are included.

- cache:

  Logical. Use cached data if available (default `TRUE`).

## Value

A data frame with columns:

- date:

  Date. 1 January of each year.

- value:

  Numeric. Government debt as a percentage of GDP.

## See also

Other macro:
[`ecb_gdp()`](https://charlescoverdale.github.io/readecb/reference/ecb_gdp.md),
[`ecb_unemployment()`](https://charlescoverdale.github.io/readecb/reference/ecb_unemployment.md)

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try({
  ecb_government_debt(from = "2000")
})
#> ℹ Fetching government debt-to-GDP ratio
#> ✔ Fetching government debt-to-GDP ratio [2.2s]
#> 
#>          date   value
#> 1  2000-01-01 69.1991
#> 2  2001-01-01 68.1227
#> 3  2002-01-01 68.0061
#> 4  2003-01-01 69.2591
#> 5  2004-01-01 69.5340
#> 6  2005-01-01 70.1466
#> 7  2006-01-01 68.0928
#> 8  2007-01-01 65.7147
#> 9  2008-01-01 69.3401
#> 10 2009-01-01 79.7632
#> 11 2010-01-01 85.1960
#> 12 2011-01-01 87.0166
#> 13 2012-01-01 90.4616
#> 14 2013-01-01 92.4733
#> 15 2014-01-01 92.6936
#> 16 2015-01-01 90.7278
#> 17 2016-01-01 89.6001
#> 18 2017-01-01 87.0814
#> 19 2018-01-01 85.0925
#> 20 2019-01-01 83.1268
#> 21 2020-01-01 95.9503
#> 22 2021-01-01 93.2209
#> 23 2022-01-01 88.7501
#> 24 2023-01-01 86.2977
#> 25 2024-01-01 86.1242
#> 26 2025-01-01 87.2649
options(op)
# }
```
