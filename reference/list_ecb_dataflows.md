# List available ECB dataflows

Fetches the full list of dataflows from the ECB Data Portal. Each
dataflow corresponds to a dataset that can be queried with
[`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md).

## Usage

``` r
list_ecb_dataflows(cache = TRUE)
```

## Arguments

- cache:

  Logical. Use cached data if available (default `TRUE`).

## Value

A data frame with columns:

- dataflow_id:

  Character. The dataflow identifier.

- name:

  Character. Human-readable name.

## See also

Other data access:
[`clear_cache()`](https://charlescoverdale.github.io/readecb/reference/clear_cache.md),
[`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md),
[`ecb_yield_curve()`](https://charlescoverdale.github.io/readecb/reference/ecb_yield_curve.md)

## Examples

``` r
# \donttest{
op <- options(readecb.cache_dir = tempdir())
try({
  list_ecb_dataflows()
})
#> ℹ Fetching ECB dataflow list
#> ✔ Fetching ECB dataflow list [372ms]
#> 
#>     dataflow_id name
#> 1           AGR <NA>
#> 2           AME <NA>
#> 3           BKN <NA>
#> 4           BLS <NA>
#> 5           BNT <NA>
#> 6           BOP <NA>
#> 7           BSI <NA>
#> 8           BSP <NA>
#> 9           CAR <NA>
#> 10          CBD <NA>
#> 11         CBD2 <NA>
#> 12          CCP <NA>
#> 13          CES <NA>
#> 14         CISS <NA>
#> 15        CLIFS <NA>
#> 16          CMT <NA>
#> 17          CPP <NA>
#> 18         CSEC <NA>
#> 19          DCM <NA>
#> 20           DD <NA>
#> 21          DWA <NA>
#> 22          ECS <NA>
#> 23          EFS <NA>
#> 24         EMMS <NA>
#> 25          EON <NA>
#> 26          ESA <NA>
#> 27          ESB <NA>
#> 28          EST <NA>
#> 29          EWT <NA>
#> 30          EXR <NA>
#> 31          FCI <NA>
#> 32           FM <NA>
#> 33          FVC <NA>
#> 34          FXI <NA>
#> 35          GST <NA>
#> 36         HICP <NA>
#> 37          ICB <NA>
#> 38          ICO <NA>
#> 39          ICP <NA>
#> 40          IFI <NA>
#> 41          ILM <NA>
#> 42          INW <NA>
#> 43          IRS <NA>
#> 44          IVF <NA>
#> 45          KRI <NA>
#> 46          LIG <NA>
#> 47          MFI <NA>
#> 48          MIR <NA>
#> 49          MMS <NA>
#> 50         MMSR <NA>
#> 51          MPD <NA>
#> 52          NEC <NA>
#> 53          OFI <NA>
#> 54          OMO <NA>
#> 55          PAY <NA>
#> 56          PCN <NA>
#> 57          PCP <NA>
#> 58          PCT <NA>
#> 59          PDD <NA>
#> 60          PEM <NA>
#> 61          PFB <NA>
#> 62         PFBM <NA>
#> 63         PFBR <NA>
#> 64          PIS <NA>
#> 65          PLB <NA>
#> 66          PMC <NA>
#> 67          PPC <NA>
#> 68          PSN <NA>
#> 69          PSS <NA>
#> 70          PST <NA>
#> 71          PTN <NA>
#> 72          PTT <NA>
#> 73           RA <NA>
#> 74          RAI <NA>
#> 75          RDE <NA>
#> 76          RDF <NA>
#> 77         RESC <NA>
#> 78         RESH <NA>
#> 79         RESR <NA>
#> 80         RESV <NA>
#> 81          RIR <NA>
#> 82          RPP <NA>
#> 83          RPV <NA>
#> 84          RTD <NA>
#> 85         SAFE <NA>
#> 86          SEC <NA>
#> 87          SEE <NA>
#> 88       SESFOD <NA>
#> 89          SHI <NA>
#> 90          SHS <NA>
#> 91         SHSS <NA>
#> 92          SPF <NA>
#> 93          SSI <NA>
#> 94          SSP <NA>
#> 95          SST <NA>
#> 96          ST1 <NA>
#> 97          ST3 <NA>
#> 98         STBS <NA>
#> 99          STP <NA>
#> 100         STS <NA>
#> 101         SUP <NA>
#> 102         SUR <NA>
#> 103         TGB <NA>
#> 104         TRD <NA>
#> 105         WTS <NA>
#> 106          YC <NA>
options(op)
# }
```
