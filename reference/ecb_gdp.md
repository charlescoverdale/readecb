# Euro area GDP

Returns quarterly real GDP for the euro area from the ECB's national
accounts dataset (MNA). The figures are adjusted for seasons and working
days, and cover the 21 countries that use the euro now over the whole
period.

## Usage

``` r
ecb_gdp(from = NULL, to = NULL, cache = TRUE)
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

  Date. First day of the quarter.

- value:

  Numeric. GDP in the quarter in millions of euros (chain-linked
  volumes). It is not at an annual rate.

## See also

Other macro:
[`ecb_government_debt()`](https://charlescoverdale.github.io/readecb/reference/ecb_government_debt.md),
[`ecb_unemployment()`](https://charlescoverdale.github.io/readecb/reference/ecb_unemployment.md)

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try({
  ecb_gdp(from = "2020")
})
#> ℹ Fetching euro area GDP
#> ✔ Fetching euro area GDP [418ms]
#> 
#>          date   value
#> 1  2020-01-01 3018598
#> 2  2020-04-01 2681940
#> 3  2020-07-01 2991558
#> 4  2020-10-01 3000893
#> 5  2021-01-01 3027050
#> 6  2021-04-01 3091477
#> 7  2021-07-01 3150213
#> 8  2021-10-01 3172497
#> 9  2022-01-01 3196141
#> 10 2022-04-01 3226138
#> 11 2022-07-01 3243800
#> 12 2022-10-01 3241750
#> 13 2023-01-01 3235485
#> 14 2023-04-01 3242418
#> 15 2023-07-01 3249233
#> 16 2023-10-01 3250959
#> 17 2024-01-01 3266292
#> 18 2024-04-01 3274559
#> 19 2024-07-01 3292596
#> 20 2024-10-01 3302543
#> 21 2025-01-01 3318416
#> 22 2025-04-01 3319825
#> 23 2025-07-01 3330068
#> 24 2025-10-01 3338083
#> 25 2026-01-01 3337839
#> 26 2026-04-01 3359746
#> 27 2026-07-01 3372896
options(op)
# }
```
