# The datasets of the European Central Bank

The ECB calls them dataflows. Use the code in
[`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md),
or put it after `https://data.ecb.europa.eu/data/datasets/` to see the
series in it.

## Usage

``` r
list_ecb_dataflows(cache = TRUE)
```

## Arguments

- cache:

  Use a copy saved in the last 24 hours, if there is one? `FALSE`
  downloads again and saves nothing.

## Value

A data frame with one row for each dataflow, and the columns
`dataflow_id` (its code) and `name` (`NA` if the ECB gives none).

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try({
  flows <- list_ecb_dataflows()
  flows[grepl("bank", flows$name, ignore.case = TRUE), ]
})
#> Downloading from the European Central Bank.
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■                 
#> Waiting 2s for throttling delay ■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■  
#>     dataflow_id                                          name
#> 3           BKN                          Banknotes statistics
#> 4           BLS                Bank Lending Survey Statistics
#> 5           BNT Shipments of Euro Banknotes Statistics (ESCB)
#> 10          CBD       Statistics on Consolidated Banking Data
#> 11         CBD2                     Consolidated Banking data
#> 25          EON            EONIA: Euro Interbank Offered Rate
#> 93          SSI     Banking structural statistical indicators
#> 101         SUP                Supervisory Banking Statistics
options(op)
# }
```
