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
#> ✔ Fetching ECB dataflow list [264ms]
#> 
#>     dataflow_id
#> 1           AGR
#> 2           AME
#> 3           BKN
#> 4           BLS
#> 5           BNT
#> 6           BOP
#> 7           BSI
#> 8           BSP
#> 9           CAR
#> 10          CBD
#> 11         CBD2
#> 12          CCP
#> 13          CES
#> 14         CISS
#> 15        CLIFS
#> 16          CMT
#> 17          CPP
#> 18         CSEC
#> 19          DCM
#> 20           DD
#> 21          DWA
#> 22          ECS
#> 23          EFS
#> 24         EMMS
#> 25          EON
#> 26          ESA
#> 27          ESB
#> 28          EST
#> 29          EWT
#> 30          EXR
#> 31          FCI
#> 32           FM
#> 33          FVC
#> 34          FXI
#> 35          GST
#> 36         HICP
#> 37          ICB
#> 38          ICO
#> 39          ICP
#> 40          IFI
#> 41          ILM
#> 42          INW
#> 43          IRS
#> 44          IVF
#> 45          KRI
#> 46          LIG
#> 47          MFI
#> 48          MIR
#> 49          MMS
#> 50         MMSR
#> 51          MPD
#> 52          NEC
#> 53          OFI
#> 54          OMO
#> 55          PAY
#> 56          PCN
#> 57          PCP
#> 58          PCT
#> 59          PDD
#> 60          PEM
#> 61          PFB
#> 62         PFBM
#> 63         PFBR
#> 64          PIS
#> 65          PLB
#> 66          PMC
#> 67          PPC
#> 68          PSN
#> 69          PSS
#> 70          PST
#> 71          PTN
#> 72          PTT
#> 73           RA
#> 74          RAI
#> 75          RDE
#> 76          RDF
#> 77         RESC
#> 78         RESH
#> 79         RESR
#> 80         RESV
#> 81          RIR
#> 82          RPP
#> 83          RPV
#> 84          RTD
#> 85         SAFE
#> 86          SEC
#> 87          SEE
#> 88       SESFOD
#> 89          SHI
#> 90          SHS
#> 91         SHSS
#> 92          SPF
#> 93          SSI
#> 94          SSP
#> 95          SST
#> 96          ST1
#> 97          ST3
#> 98         STBS
#> 99          STP
#> 100         STS
#> 101         SUP
#> 102         SUR
#> 103         TGB
#> 104         TRD
#> 105         WTS
#> 106          YC
#>                                                                                                                        name
#> 1                                                                                                                       AGR
#> 2                                                                                                                     AMECO
#> 3                                                                                                      Banknotes statistics
#> 4                                                                                            Bank Lending Survey Statistics
#> 5                                                                             Shipments of Euro Banknotes Statistics (ESCB)
#> 6                                            Euro Area Balance of Payments and International Investment Position Statistics
#> 7                                                                                                       Balance Sheet Items
#> 8                                                           Balance Sheet Items Statistics (tables 2 to 5 of the Blue Book)
#> 9                                                                                                                       CAR
#> 10                                                                                  Statistics on Consolidated Banking Data
#> 11                                                                                                Consolidated Banking data
#> 12                                                                                 Central Counterparty Clearing Statistics
#> 13                                                                                             Consumer Expectations Survey
#> 14                                                                                   Composite Indicator of Systemic Stress
#> 15                                                                          Country-Level Index of Financial Stress (CLIFS)
#> 16                                                                                  Macro-Finance Financial Condition Index
#> 17                                                                                     Commercial Property Price Statistics
#> 18                                                                                                                     CSEC
#> 19                                                                                              Dealogic DCM analytics data
#> 20                                                                                                             Derived Data
#> 21                                                                                                                      DWA
#> 22                                                                                                                      ECS
#> 23                                                                                                 ECB Financial Statements
#> 24                                                                                         Extended Money Market Statistics
#> 25                                                                                       EONIA: Euro Interbank Offered Rate
#> 26                                                                                                  ESA95 National Accounts
#> 27                                                                     European Union Balance of Payments (Source Eurostat)
#> 28                                                                                                     Euro Short-Term Rate
#> 29                                                                                                         ECB wage tracker
#> 30                                                                                                           Exchange Rates
#> 31                                                                                                                      FCI
#> 32                                                                                                    Financial market data
#> 33                                                                                            Financial Vehicle Corporation
#> 34                                                                                              Foreign Exchange Statistics
#> 35                                                                                                    Government Statistics
#> 36                                                                                               Indices of Consumer Prices
#> 37                                                                            Insurance Corporations Assets and Liabilities
#> 38                                                                                        Insurance Corporations Operations
#> 39                                                                                               Indices of Consumer prices
#> 40                                                                                      Indicators of Financial Integration
#> 41                                                                                            Internal Liquidity Management
#> 42                                                                                       Indicator of negotiated wage rates
#> 43                                                                                                 Interest rate statistics
#> 44                                                                                Investment Funds Balance Sheet Statistics
#> 45                                                                                                  EBA Key Risk Indicators
#> 46                                                                                        Large Insurance Groups Statistics
#> 47                                                                                                             List of MFIs
#> 48                                                                                             MFI Interest Rate Statistics
#> 49                                                                                                      Money Market Survey
#> 50                                                                                       Money Market Statistical Reporting
#> 51                                                                                        Macroeconomic Projection Database
#> 52                                                                                                                      NEC
#> 53                                                                                           Other Financial Intermediaries
#> 54                                                                                                   Open market operations
#> 55                                                                                                                      PAY
#> 56                                                                                                                      PCN
#> 57                                                                                                                      PCP
#> 58                                                                                                                      PCT
#> 59                                                                                                                      PDD
#> 60                                                                                                                      PEM
#> 61                                                                                      Pension Fund Assets and Liabilities
#> 62                                                                                          Pension funds number of members
#> 63                                                                                                 Pension funds Regulation
#> 64                                                                                                                      PIS
#> 65                                                                                  Losses due to fraud by liability bearer
#> 66                                                                                                                      PMC
#> 67                                                                                                                      PPC
#> 68                                                                                                                      PSN
#> 69                                                                               Payments and Settlement Systems Statistics
#> 70                                                                                                                      PST
#> 71                                                                                                                      PTN
#> 72                                                                                                                      PTT
#> 73                                                                                 International Reserves of the Eurosystem
#> 74                                                                                               Risk Assessment Indicators
#> 75                                                                                                      Risk Dashboard data
#> 76                                                                                                      Risk Dashboard data
#> 77                                                                                               Commercial Property Prices
#> 78                                                                                            Structural Housing Indicators
#> 79                                                                                                   Real Estate Statistics
#> 80                                                                                           Residential Property Valuation
#> 81                                                                                                    Retail Interest Rates
#> 82                                                                              Residential Property Price Index Statistics
#> 83                                                                                           Residential Property Valuation
#> 84                                                                                   Real Time Database (research database)
#> 85                                                                                  Survey on the Access to Finance of SMEs
#> 86                                                                                                               Securities
#> 87                                                                                 Securities exchange - Trading Statistics
#> 88  Survey on credit terms and conditions in euro-denominated securities financing and over-the-counter derivatives markets
#> 89                                                                                 Structural Housing Indicators Statistics
#> 90                                                                                            Securities Holding Statistics
#> 91                                                                                                                     SHSS
#> 92                                                                                       Survey of Professional Forecasters
#> 93                                                                                Banking structural statistical indicators
#> 94                                                                             Structural Financial Indicators for Payments
#> 95                                                                                         Securities Settlement Statistics
#> 96                                                                            Balance of Payments statistics, national data
#> 97                   Euro Area Balance of Payments and International Investment Position Statistics, Geographical Breakdown
#> 98                                                                                           Short-Term Business Statistics
#> 99                                                                                                                STEP data
#> 100                                                                                                   Short-Term Statistics
#> 101                                                                                          Supervisory Banking Statistics
#> 102                                                                                                         Opinion Surveys
#> 103                                                                                                         Target Balances
#> 104                                                                                                          External Trade
#> 105                                                                                                           Trade weights
#> 106                                                                                     Financial market data - yield curve
options(op)
# }
```
