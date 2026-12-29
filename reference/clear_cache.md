# Delete the saved copies of ECB data

Downloads are saved in `tools::R_user_dir("readecb", "cache")`, or in
the folder set with `options(readecb.cache_dir = )`, and used again for
24 hours. `options(readecb.cache_ttl = )` changes the number of hours.
In a folder of your own, only files that readecb saved are deleted.

## Usage

``` r
clear_cache()
```

## Value

The number of files deleted, invisibly.

## Examples

``` r
op <- options(readecb.cache_dir = file.path(tempdir(), "readecb"))
clear_cache()
#> Deleted 0 saved files from /tmp/RtmpJegBPc/readecb.
options(op)
```
