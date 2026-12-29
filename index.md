# readecb

Download interest rates, the cost of borrowing, inflation, bond yields
and exchange rates from the European Central Bank (ECB) into R.

## Twenty-one countries share one interest rate. They do not share its effects.

On 1 January 2026 Bulgaria became the 21st country of the euro area. The
ECB sets interest rates for all of them at once, and aims for inflation
of 2 per cent across the whole area. What a family in Riga pays for a
mortgage, or how fast prices rise in Rome, is another matter.

The ECB publishes the figures to follow all of this, free, on its [Data
Portal](https://data.ecb.europa.eu). A few things make them hard to use:

- **Every series has a key.** What companies pay to borrow is
  `MIR.M.U2.B.A2I.AM.R.A.2240.EUR.N`. A few letters away,
  `MIR.M.U2.B.A2B.F.R.A.2250.EUR.N` is what households pay on consumer
  loans at a variable rate, or fixed for up to a year: 7.15 per cent in
  October 2026, not 3.91. This package mixed up those two up to and
  including version 0.1.5
- **Series move.** Inflation went to a new dataset in 2026. The old one
  still answers, but it stops in December 2025
- **The euro area grows.** Some figures cover the countries that used
  the euro at the time, and others the same countries in every year

`readecb` knows the keys of the most used series. It checks that the
reply is the series you asked for, saves it, and returns a data frame.
Each help page gives the ECB’s own name for the series, with a link.

## How is this different from what already exists?

You can ask the ECB yourself, if you know the key:

``` r

# Without readecb
raw <- read.csv(paste0(
  "https://data-api.ecb.europa.eu/service/data/",
  "MIR/M.DE+FR.B.A2C.AM.R.A.2250.EUR.N?format=csvdata"
))
raw$date <- as.Date(paste0(raw$TIME_PERIOD, "-01"))
raw <- raw[c("date", "REF_AREA", "OBS_VALUE")]

# With readecb
mortgages <- ecb_mortgage_rates(c("DE", "FR"))
```

[ecb](https://CRAN.R-project.org/package=ecb) by Eric Persson also reads
the whole Data Portal. It takes a key, and has functions to look up the
datasets and what a series is.
[bbk](https://CRAN.R-project.org/package=bbk) by Maximilian Mücke does
the same for more than twenty central banks, and also has the ECB’s
exchange rates by name. Both suit you if you work with keys. `readecb`
has the common series by name.

## Installation

``` r

install.packages("readecb")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/readecb")
```

This page describes the development version. The [change
log](https://charlescoverdale.github.io/readecb/news/) lists what
differs from the version on CRAN, where
[`ecb_lending_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_lending_rates.md)
returns the wrong series.

## Examples

Prices rise, the ECB acts, and borrowers feel it. Each example takes the
next step.

### 1. Is inflation back at 2 per cent?

``` r

library(readecb)

inflation <- ecb_hicp(from = "2019", to = "2026-11")

par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
plot(inflation$date, inflation$value, type = "l", lwd = 2, col = "#1f4e79",
     ylim = c(-2, 12), yaxs = "i", xlab = "", ylab = "Per cent")
abline(h = 2, lty = 2, col = "#c0504d")
text(as.Date("2019-01-01"), 2, "Target", pos = 3, offset = 0.3, col = "#c0504d")
title("Annual inflation in the euro area", adj = 0, font.main = 1)
```

![Line chart of annual inflation in the euro area from January 2019 to
November 2026, with the ECB's target of 2 per
cent](reference/figures/README-inflation-1.png)

It was, and then it left again. Inflation peaked at 10.6 per cent in
October 2022, fell to 1.7 by January 2026, and was 3.7 in November 2026.

### 2. Where is it highest?

``` r

euro_area <- c("AT", "BE", "BG", "CY", "DE", "EE", "ES", "FI", "FR", "GR", "HR",
               "IE", "IT", "LT", "LU", "LV", "MT", "NL", "PT", "SI", "SK")

now <- ecb_hicp(euro_area, from = "2026-11", to = "2026-11")
now <- now[order(-now$value), ]
head(now, 3)
#>          date country value
#> 3  2026-11-01      BG   6.0
#> 14 2026-11-01      LT   6.0
#> 13 2026-11-01      IT   5.6
tail(now, 3)
#>          date country value
#> 5  2026-11-01      DE   2.7
#> 17 2026-11-01      MT   2.4
#> 21 2026-11-01      SK   2.2
```

In Bulgaria and Lithuania, at 6.0 per cent in November 2026. Slovakia
had the lowest, at 2.2. The ECB has one interest rate for both.

### 3. What did the ECB do, and did borrowers notice?

The deposit facility rate is what the ECB pays banks on money they leave
with it overnight, and the one it now steers by.

``` r

policy    <- ecb_policy_rates(from = "2019", to = "2026-10")
deposit   <- policy[policy$rate == "Deposit facility rate", ]
mortgages <- ecb_mortgage_rates(from = "2019", to = "2026-10")
companies <- ecb_lending_rates(from = "2019", to = "2026-10")

par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
plot(deposit$date, deposit$value, type = "s", lwd = 2, col = "grey40",
     ylim = c(-1, 7), yaxs = "i", xlab = "", ylab = "Per cent a year")
lines(mortgages$date, mortgages$value, lwd = 2, col = "#c0504d")
lines(companies$date, companies$value, lwd = 2, col = "#1f4e79")
legend("topleft", c("Companies, new loans", "Households, new mortgages", "ECB deposit rate"),
       lwd = 2, col = c("#1f4e79", "#c0504d", "grey40"), bty = "n")
title("The ECB's rate and what borrowers pay", adj = 0, font.main = 1)
```

![Line chart of the ECB's deposit rate and the cost of borrowing for
home buyers and companies in the euro area, from January 2019 to October
2026](reference/figures/README-borrowing-1.png)

They did, but not all the same. Between January 2022 and October 2023
the ECB raised its rate from -0.50 to 4.00 per cent. New loans to
companies went from 1.43 to 5.28, and new mortgages only from 1.33 to
3.92.

### 4. What does a mortgage cost in each country?

``` r

homes <- ecb_mortgage_rates(euro_area, from = "2026-10", to = "2026-10")
homes <- homes[order(homes$value), ]

par(mar = c(4, 3, 2.5, 2), las = 1)
bars <- barplot(homes$value, names.arg = homes$country, horiz = TRUE, border = NA,
                col = "#1f4e79", xlim = c(0, 5), xlab = "Per cent a year", cex.names = 0.8)
text(homes$value, bars, formatC(homes$value, format = "f", digits = 2), pos = 4, cex = 0.8, xpd = TRUE)
title("Average rate on new mortgages, October 2026", adj = 0, font.main = 1)
```

![Bar chart of the average rate on new mortgages in the 21 countries of
the euro area in October 2026](reference/figures/README-countries-1.png)

From 1.86 per cent in Malta to 4.55 in Latvia. A home buyer in Germany
paid 4.26, and one in France 3.23. The average mixes loans with short
and long fixes, so part of a difference can be the mix.

### 5. What does the yield curve say?

The yield curve shows what governments with the best credit rating pay
to borrow, by the length of the loan.

``` r

curve <- ecb_yield_curve(c("3M", "2Y", "5Y", "10Y", "30Y"), from = "2026-12-24", to = "2026-12-24")
curve
#>         date tenor    value
#> 1 2026-12-24    3M 2.841933
#> 2 2026-12-24    2Y 3.022015
#> 3 2026-12-24    5Y 3.040270
#> 4 2026-12-24   10Y 3.299950
#> 5 2026-12-24   30Y 3.673430
```

It slopes up: 2.84 per cent for three months, and 3.67 for 30 years. For
any other series, find its key on the [Data
Portal](https://data.ecb.europa.eu) and use
[`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md).

## Functions

### Interest rates

| Function | What you get | From |
|----|----|----|
| [`ecb_policy_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_policy_rates.md) | The ECB’s three key rates, for every day | 1999 |
| [`ecb_estr()`](https://charlescoverdale.github.io/readecb/reference/ecb_estr.md) | The euro short-term rate, which banks pay to borrow overnight | October 2019 |
| [`ecb_euribor()`](https://charlescoverdale.github.io/readecb/reference/ecb_euribor.md) | Euribor for 1, 3, 6 and 12 months, as monthly averages | 1994, five years before Euribor itself |
| [`ecb_yield_curve()`](https://charlescoverdale.github.io/readecb/reference/ecb_yield_curve.md) | Yields of government bonds rated AAA, from 3 months to 30 years, daily | September 2004 |

### Borrowing and money

| Function | What you get | From |
|----|----|----|
| [`ecb_mortgage_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_mortgage_rates.md) | What households pay on new loans to buy a home, by country and month | 2003 |
| [`ecb_lending_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_lending_rates.md) | What companies pay on new loans, by country and month | 2003 |
| [`ecb_money_supply()`](https://charlescoverdale.github.io/readecb/reference/ecb_money_supply.md) | M1, M2 and M3 in EUR million, by month | 1980 |

### Prices and exchange rates

| Function | What you get | From |
|----|----|----|
| [`ecb_hicp()`](https://charlescoverdale.github.io/readecb/reference/ecb_hicp.md) | Inflation and the consumer price index, for the euro area and each EU country, by month | 1996 |
| [`ecb_exchange_rate()`](https://charlescoverdale.github.io/readecb/reference/ecb_exchange_rate.md) | What one euro buys in 29 currencies, and in 15 that have ended or are no longer published, by day or month | 1999 |

### Any series, and saved files

| Function | What you get |
|----|----|
| [`ecb_get()`](https://charlescoverdale.github.io/readecb/reference/ecb_get.md) | Any series on the Data Portal, by its key |
| [`list_ecb_dataflows()`](https://charlescoverdale.github.io/readecb/reference/list_ecb_dataflows.md) | The ECB’s 106 datasets |
| [`clear_cache()`](https://charlescoverdale.github.io/readecb/reference/clear_cache.md) | Deletes the files the package has saved |

### Good to know

- **Which euro area.** `"U2"` is what the ECB calls “Euro area (changing
  composition)”: the countries that used the euro at the time. For
  inflation, `ecb_hicp("I10")` is the 21 of today throughout, from
  December 2000 (the index starts a year earlier)
- **Country codes** are the usual two letters. Greece is `"GR"`
- **Weekends and holidays** have no exchange rate, yield or short-term
  rate, so those days are not in the table. The key rates have every day
- **The season.** The money supply and the price index are not adjusted
  for it. The help page of
  [`ecb_money_supply()`](https://charlescoverdale.github.io/readecb/reference/ecb_money_supply.md)
  has the key of the adjusted M3, and of the growth rate that the ECB
  announces
- **Company loans** count overdrafts, and leave out banks and other
  financial firms. Consumer loans are not in either borrowing function
- **Saved files.** Downloads are kept in
  `tools::R_user_dir("readecb", "cache")` for 24 hours. `cache = FALSE`
  downloads again, `options(readecb.cache_ttl = 168)` keeps them for a
  week, and `options(readecb.cache_dir = "path")` saves elsewhere
- **When the site is down,** you get the saved copy and a warning with
  its date
- **Many requests in a row** make the ECB block a connection for a
  while, so the package sends five at once at most, and then one every
  two seconds. Ask for several countries in one call

## Academic references

- Altavilla, C., Brugnolini, L., Gürkaynak, R. S., Motto, R. and
  Ragusa, G. (2019). Measuring euro area monetary policy. *Journal of
  Monetary Economics*, 108, 162-179.
  [doi:10.1016/j.jmoneco.2019.08.016](https://doi.org/10.1016/j.jmoneco.2019.08.016).
  How the yield curve moves when the ECB announces a decision and when
  it explains it. Comes with a public database of price changes on those
  days.
- European Central Bank (2013). Assessing the retail bank interest rate
  pass-through in the euro area at times of financial fragmentation.
  *Monthly Bulletin*, August 2013.
  [ECB](https://www.ecb.europa.eu/pub/pdf/mobu/mb201308en.pdf). The
  source of the cost-of-borrowing indicators in
  [`ecb_mortgage_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_mortgage_rates.md)
  and
  [`ecb_lending_rates()`](https://charlescoverdale.github.io/readecb/reference/ecb_lending_rates.md),
  and a study of why low policy rates did not reach borrowers in every
  country.
- Svensson, L. E. O. (1994). Estimating and interpreting forward
  interest rates: Sweden 1992-1994. *NBER Working Paper* 4871.
  [doi:10.3386/w4871](https://doi.org/10.3386/w4871). The type of curve
  that the ECB fits, and how to read market expectations from it.

## Related packages

| Package | What it adds |
|----|----|
| [boe](https://github.com/charlescoverdale/boe) | The same kind of data from the Bank of England |
| [fred](https://github.com/charlescoverdale/fred) | US data from the Federal Reserve Bank of St. Louis |
| [readoecd](https://github.com/charlescoverdale/readoecd) | Growth, inflation, unemployment and tax in the 38 members of the OECD |
| [readimf](https://github.com/charlescoverdale/readimf) | Data from the International Monetary Fund |
| [yieldcurves](https://github.com/charlescoverdale/yieldcurves) | Fit your own yield curves |
| [inflationkit](https://github.com/charlescoverdale/inflationkit) | Take inflation apart |
| [eurostat](https://CRAN.R-project.org/package=eurostat) | Growth, jobs, public debt and everything else from Eurostat |
| [ecb](https://CRAN.R-project.org/package=ecb) | The ECB’s Data Portal by key |
| [bbk](https://CRAN.R-project.org/package=bbk) | More than twenty central banks by key |

## Licence

The package is under the MIT licence. The ECB’s statistics may be
[reused free of
charge](https://www.ecb.europa.eu/stats/ecb_statistics/governance_and_quality_framework/html/usage_policy.en.html)
if you leave them unchanged and quote the source:

> Source: ECB statistics.

If you work something out from them, the ECB’s
[terms](https://www.ecb.europa.eu/services/using-our-site/disclaimer/html/index.en.html)
ask you to say so. The free reuse does not cover data from others.
Euribor belongs to the [European Money Markets
Institute](https://www.emmi-benchmarks.eu/terms-of-use/) and reaches the
ECB from Refinitiv, so ask before you republish it. Inflation is from
Eurostat, which [allows
reuse](https://ec.europa.eu/eurostat/help/copyright-notice) with its
name as the source. All figures and charts on this page come from the
ECB, and those of inflation from Eurostat.

This package is not made or endorsed by the ECB. Please report problems
at [GitHub Issues](https://github.com/charlescoverdale/readecb/issues).

## Keywords

European Central Bank, ECB, euro area, interest rates, deposit facility
rate, Euribor, ESTR, mortgage rates, cost of borrowing, inflation, HICP,
yield curve, exchange rates, money supply, monetary policy
