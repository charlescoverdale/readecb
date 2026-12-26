# Fetch any ECB dataflow

Fetches any of the ECB's data by dataflow and key.
[`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md)
lists the dataflows. The key has one code for each dimension, separated
by dots. Leave a dimension empty for all its values, and join several
with `+`. The key of every series is on its page at
<https://data.ecb.europa.eu>.

## Usage

``` r
ecb_get(dataflow, key, from = NULL, to = NULL, cache = TRUE)
```

## Arguments

- dataflow:

  Character. The dataflow identifier (e.g. `"EXR"`, `"FM"`).

- key:

  Character. The SDMX dimension key (e.g. `"M.USD.EUR.SP00.A"`).

- from, to:

  Optional first and last period: a year (`"2024"`), quarter
  (`"2024-Q1"`), month (`"2024-03"`) or day (`"2024-03-15"`), or a
  `Date`. Both ends are included.

- cache:

  Logical. Use cached data if available (default `TRUE`).

## Value

A data frame with one row per observation. `TIME_PERIOD` is the first
day of each period, as a `Date`, and `OBS_VALUE` is numeric. The other
columns are the dimensions of the dataflow, as text.

## See also

Other data access:
[`clear_cache()`](https://charlescoverdale.github.io/readecb/reference/clear_cache.md),
[`ecb_yield_curve()`](https://charlescoverdale.github.io/readecb/reference/ecb_yield_curve.md),
[`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md)

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try({
  # Fetch EUR/USD monthly exchange rate
  ecb_get("EXR", "M.USD.EUR.SP00.A", from = "2024-01")
})
#> ℹ Fetching EXR data
#> ✔ Fetching EXR data [9ms]
#> 
#>                     KEY FREQ CURRENCY CURRENCY_DENOM EXR_TYPE EXR_SUFFIX
#> 1  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 2  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 3  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 4  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 5  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 6  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 7  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 8  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 9  EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 10 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 11 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 12 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 13 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 14 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 15 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 16 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 17 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 18 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 19 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 20 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 21 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 22 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 23 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 24 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 25 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 26 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 27 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 28 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 29 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 30 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 31 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 32 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 33 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 34 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#> 35 EXR.M.USD.EUR.SP00.A    M      USD            EUR     SP00          A
#>    TIME_PERIOD OBS_VALUE
#> 1   2024-01-01  1.090514
#> 2   2024-02-01  1.079471
#> 3   2024-03-01  1.087220
#> 4   2024-04-01  1.072776
#> 5   2024-05-01  1.081223
#> 6   2024-06-01  1.075900
#> 7   2024-07-01  1.084409
#> 8   2024-08-01  1.101218
#> 9   2024-09-01  1.110600
#> 10  2024-10-01  1.090435
#> 11  2024-11-01  1.063014
#> 12  2024-12-01  1.047875
#> 13  2025-01-01  1.035373
#> 14  2025-02-01  1.041250
#> 15  2025-03-01  1.080681
#> 16  2025-04-01  1.121395
#> 17  2025-05-01  1.127805
#> 18  2025-06-01  1.151619
#> 19  2025-07-01  1.167687
#> 20  2025-08-01  1.163143
#> 21  2025-09-01  1.173223
#> 22  2025-10-01  1.163043
#> 23  2025-11-01  1.156020
#> 24  2025-12-01  1.170871
#> 25  2026-01-01  1.173824
#> 26  2026-02-01  1.182395
#> 27  2026-03-01  1.155832
#> 28  2026-04-01  1.170640
#> 29  2026-05-01  1.167320
#> 30  2026-06-01  1.151800
#> 31  2026-07-01  1.141748
#> 32  2026-08-01  1.159310
#> 33  2026-09-01  1.151323
#> 34  2026-10-01  1.120159
#> 35  2026-11-01  1.106352
options(op)
# }
```
