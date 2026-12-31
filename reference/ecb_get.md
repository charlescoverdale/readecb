# Any series of the European Central Bank, by its key

[`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md)
lists the ECB's datasets, which it calls dataflows. The key of every
series is on its page at <https://data.ecb.europa.eu>. It has one code
for each dimension, separated by dots. Join several codes with `+`, or
leave a place empty for all of them: `"M..EUR.SP00.A"` is every
currency.

## Usage

``` r
ecb_get(dataflow, key, from = NULL, to = NULL, cache = TRUE)
```

## Arguments

- dataflow:

  The dataflow, such as `"EXR"`.

- key:

  The key without the dataflow in front, such as `"M.USD.EUR.SP00.A"`.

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

A data frame with one row for each observation and the ECB's own
columns. `TIME_PERIOD` is a `Date`, the first day of the period, and
`OBS_VALUE` a number, `NA` where the ECB gives none. The rest are codes,
as text. If the ECB has nothing in the range, the table is empty, there
is a warning, and the columns are `KEY`, `TIME_PERIOD` and `OBS_VALUE`.

## Details

The first code is the frequency, such as `M` for monthly or `W` for
weekly. Ask for one at a time if you give a range: with several, the ECB
leaves out a period that is only partly in the range. A week counts as
part of the month or year that its Monday is in.

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
# M3 adjusted for the season, as in the ECB's press releases
try(ecb_get("BSI", "M.U2.Y.V.M30.X.1.U2.2300.Z01.E", from = "2024"))
#> Downloading from the European Central Bank.
#>                                   KEY FREQ REF_AREA ADJUSTMENT BS_REP_SECTOR
#> 1  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 2  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 3  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 4  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 5  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 6  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 7  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 8  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 9  BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 10 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 11 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 12 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 13 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 14 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 15 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 16 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 17 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 18 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 19 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 20 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 21 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 22 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 23 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 24 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 25 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 26 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 27 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 28 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 29 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 30 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 31 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 32 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 33 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 34 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#> 35 BSI.M.U2.Y.V.M30.X.1.U2.2300.Z01.E    M       U2          Y             V
#>    BS_ITEM MATURITY_ORIG DATA_TYPE COUNT_AREA BS_COUNT_SECTOR CURRENCY_TRANS
#> 1      M30             X         1         U2            2300            Z01
#> 2      M30             X         1         U2            2300            Z01
#> 3      M30             X         1         U2            2300            Z01
#> 4      M30             X         1         U2            2300            Z01
#> 5      M30             X         1         U2            2300            Z01
#> 6      M30             X         1         U2            2300            Z01
#> 7      M30             X         1         U2            2300            Z01
#> 8      M30             X         1         U2            2300            Z01
#> 9      M30             X         1         U2            2300            Z01
#> 10     M30             X         1         U2            2300            Z01
#> 11     M30             X         1         U2            2300            Z01
#> 12     M30             X         1         U2            2300            Z01
#> 13     M30             X         1         U2            2300            Z01
#> 14     M30             X         1         U2            2300            Z01
#> 15     M30             X         1         U2            2300            Z01
#> 16     M30             X         1         U2            2300            Z01
#> 17     M30             X         1         U2            2300            Z01
#> 18     M30             X         1         U2            2300            Z01
#> 19     M30             X         1         U2            2300            Z01
#> 20     M30             X         1         U2            2300            Z01
#> 21     M30             X         1         U2            2300            Z01
#> 22     M30             X         1         U2            2300            Z01
#> 23     M30             X         1         U2            2300            Z01
#> 24     M30             X         1         U2            2300            Z01
#> 25     M30             X         1         U2            2300            Z01
#> 26     M30             X         1         U2            2300            Z01
#> 27     M30             X         1         U2            2300            Z01
#> 28     M30             X         1         U2            2300            Z01
#> 29     M30             X         1         U2            2300            Z01
#> 30     M30             X         1         U2            2300            Z01
#> 31     M30             X         1         U2            2300            Z01
#> 32     M30             X         1         U2            2300            Z01
#> 33     M30             X         1         U2            2300            Z01
#> 34     M30             X         1         U2            2300            Z01
#> 35     M30             X         1         U2            2300            Z01
#>    BS_SUFFIX TIME_PERIOD OBS_VALUE
#> 1          E  2024-01-01  16094618
#> 2          E  2024-02-01  16119135
#> 3          E  2024-03-01  16167531
#> 4          E  2024-04-01  16215527
#> 5          E  2024-05-01  16240677
#> 6          E  2024-06-01  16357602
#> 7          E  2024-07-01  16370450
#> 8          E  2024-08-01  16470932
#> 9          E  2024-09-01  16543599
#> 10         E  2024-10-01  16584030
#> 11         E  2024-11-01  16681517
#> 12         E  2024-12-01  16762952
#> 13         E  2025-01-01  16768353
#> 14         E  2025-02-01  16832280
#> 15         E  2025-03-01  16829354
#> 16         E  2025-04-01  16886797
#> 17         E  2025-05-01  16915842
#> 18         E  2025-06-01  16922434
#> 19         E  2025-07-01  16929636
#> 20         E  2025-08-01  16934240
#> 21         E  2025-09-01  16986481
#> 22         E  2025-10-01  17081506
#> 23         E  2025-11-01  17168234
#> 24         E  2025-12-01  17194713
#> 25         E  2026-01-01  17315916
#> 26         E  2026-02-01  17343853
#> 27         E  2026-03-01  17439944
#> 28         E  2026-04-01  17451322
#> 29         E  2026-05-01  17521020
#> 30         E  2026-06-01  17616657
#> 31         E  2026-07-01  17637772
#> 32         E  2026-08-01  17661800
#> 33         E  2026-09-01  17717506
#> 34         E  2026-10-01  17768402
#> 35         E  2026-11-01  17764057
options(op)
# }
```
