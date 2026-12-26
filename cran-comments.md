# CRAN submission comments: readecb

## Reason for this submission

Data-correctness fixes. `ecb_lending_rates()` returned the rate on consumer
loans instead of the rate companies pay, `list_ecb_dataflows()` returned no
names, and `ecb_get()` changed some of the ECB's codes. Details in NEWS.md.

## R CMD check results

0 errors | 0 warnings | 0 notes.

All tests that reach the ECB Data Portal are skipped on CRAN, and every
example that does so is wrapped in `try()` inside `\donttest{}`.

## Downstream dependencies

None on CRAN.
