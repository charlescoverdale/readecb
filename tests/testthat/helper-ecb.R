# A stand-in for the ECB's website. No test but test-live.R uses the internet.
# The rows of data in the tests are the ECB's own, of December 2026, apart from
# Euribor: its owner does not let others publish it, so those figures are made up.
local_ecb <- function(body = "", status = 200L, type = "text/csv", env = parent.frame()) {
  seen <- new.env()
  seen$urls <- character()
  httr2::local_mocked_responses(function(req) {
    seen$urls <- c(seen$urls, req$url)
    text <- paste(body, collapse = "\n")
    httr2::response(status, url = req$url, headers = list(`content-type` = type),
                    body = if (nzchar(text)) charToRaw(text) else raw())
  }, env = env)
  seen
}

local_ecb_down <- function(env = parent.frame()) {
  httr2::local_mocked_responses(function(req) stop("Could not resolve host"), env = env)
}

# An empty folder for saved files, for the length of one test.
local_cache <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(readecb.cache_dir = dir, .local_envir = env)
  dir
}

quiet <- suppressMessages
day <- as.Date

RATES <- c("KEY,FREQ,REF_AREA,TIME_PERIOD,OBS_VALUE",
           "MIR.M.FR.B.A2I.AM.R.A.2240.EUR.N,M,FR,2026-10,3.76",
           "MIR.M.DE.B.A2I.AM.R.A.2240.EUR.N,M,DE,2026-10,3.99",
           "MIR.M.DE.B.A2I.AM.R.A.2240.EUR.N,M,DE,2026-09,3.98")
