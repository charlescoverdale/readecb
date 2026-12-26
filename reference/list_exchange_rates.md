# List available exchange rate currencies

Returns the currencies for which the ECB publishes an exchange rate
against the euro, including those that have ended or are no longer
quoted. No network call is made.

## Usage

``` r
list_exchange_rates()
```

## Value

A data frame with columns:

- code:

  Character. ISO 4217 currency code.

- currency:

  Character. Currency name.

- last:

  Date. The last month with a rate, or `NA` if the ECB still publishes
  it.

## See also

Other exchange rates:
[`ecb_exchange_rate()`](https://charlescoverdale.github.io/readecb/reference/ecb_exchange_rate.md)

## Examples

``` r
list_exchange_rates()
#>    code              currency       last
#> 1   USD             US dollar       <NA>
#> 2   JPY          Japanese yen       <NA>
#> 3   GBP        Pound sterling       <NA>
#> 4   CHF           Swiss franc       <NA>
#> 5   AUD     Australian dollar       <NA>
#> 6   CAD       Canadian dollar       <NA>
#> 7   SEK         Swedish krona       <NA>
#> 8   NOK       Norwegian krone       <NA>
#> 9   DKK          Danish krone       <NA>
#> 10  NZD    New Zealand dollar       <NA>
#> 11  CNY Chinese yuan renminbi       <NA>
#> 12  HKD      Hong Kong dollar       <NA>
#> 13  SGD      Singapore dollar       <NA>
#> 14  KRW      South Korean won       <NA>
#> 15  THB             Thai baht       <NA>
#> 16  MYR     Malaysian ringgit       <NA>
#> 17  PHP       Philippine peso       <NA>
#> 18  IDR     Indonesian rupiah       <NA>
#> 19  INR          Indian rupee       <NA>
#> 20  BRL        Brazilian real       <NA>
#> 21  MXN          Mexican peso       <NA>
#> 22  ZAR    South African rand       <NA>
#> 23  TRY          Turkish lira       <NA>
#> 24  PLN          Polish zloty       <NA>
#> 25  CZK          Czech koruna       <NA>
#> 26  HUF      Hungarian forint       <NA>
#> 27  RON          Romanian leu       <NA>
#> 28  ISK       Icelandic krona       <NA>
#> 29  ILS        Israeli shekel       <NA>
#> 30  BGN         Bulgarian lev 2025-12-01
#> 31  HRK         Croatian kuna 2022-12-01
#> 32  RUB        Russian rouble 2022-02-01
#> 33  LTL      Lithuanian litas 2014-12-01
#> 34  LVL          Latvian lats 2013-12-01
#> 35  EEK        Estonian kroon 2010-12-01
#> 36  SKK         Slovak koruna 2008-12-01
#> 37  CYP          Cyprus pound 2007-12-01
#> 38  MTL          Maltese lira 2007-12-01
#> 39  SIT       Slovenian tolar 2006-12-01
#> 40  GRD         Greek drachma 2000-12-01
#> 41  TWD     New Taiwan dollar 2020-10-01
#> 42  ARS        Argentine peso 2020-10-01
#> 43  DZD        Algerian dinar 2020-10-01
#> 44  MAD       Moroccan dirham 2020-10-01

# Currencies with no current rate
subset(list_exchange_rates(), !is.na(last))
#>    code          currency       last
#> 30  BGN     Bulgarian lev 2025-12-01
#> 31  HRK     Croatian kuna 2022-12-01
#> 32  RUB    Russian rouble 2022-02-01
#> 33  LTL  Lithuanian litas 2014-12-01
#> 34  LVL      Latvian lats 2013-12-01
#> 35  EEK    Estonian kroon 2010-12-01
#> 36  SKK     Slovak koruna 2008-12-01
#> 37  CYP      Cyprus pound 2007-12-01
#> 38  MTL      Maltese lira 2007-12-01
#> 39  SIT   Slovenian tolar 2006-12-01
#> 40  GRD     Greek drachma 2000-12-01
#> 41  TWD New Taiwan dollar 2020-10-01
#> 42  ARS    Argentine peso 2020-10-01
#> 43  DZD    Algerian dinar 2020-10-01
#> 44  MAD   Moroccan dirham 2020-10-01
```
