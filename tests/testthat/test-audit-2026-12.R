# Regression tests for the faults found by the December 2026 audit.

test_that("clearing the cache leaves the user's own files alone", {
  dir <- tempfile("project_")
  dir.create(file.path(dir, "results"), recursive = TRUE)
  op <- options(readecb.cache_dir = dir)
  on.exit({
    options(op)
    unlink(dir, recursive = TRUE)
  }, add = TRUE)
  cached <- c("EXR_D_USD_EUR_SP00_A.csv", "dataflows.rds")
  own <- c(
    "thesis.docx",
    "my_data.rds",
    "GDP_2024.csv",
    "rates.rds",
    "results/model.csv"
  )
  for (f in cached) writeLines('KEY,FREQ,CURRENCY', file.path(dir, f))
  for (f in own) writeLines("a,b", file.path(dir, f))
  suppressMessages(clear_cache())
  expect_setequal(list.files(dir, recursive = TRUE), own)
})

test_that("the package's own cache folder is emptied whatever the file names", {
  home <- tempfile("cache_home_")
  old_env <- Sys.getenv("R_USER_CACHE_DIR", unset = NA)
  Sys.setenv(R_USER_CACHE_DIR = home)
  op <- options(readecb.cache_dir = NULL)
  on.exit({
    options(op)
    if (is.na(old_env)) Sys.unsetenv("R_USER_CACHE_DIR") else Sys.setenv(R_USER_CACHE_DIR = old_env)
    unlink(home, recursive = TRUE)
  }, add = TRUE)
  dir <- tools::R_user_dir("readecb", "cache")
  dir.create(dir, recursive = TRUE)
  writeLines("x", file.path(dir, "file_from_an_old_version.rds"))
  suppressMessages(clear_cache())
  expect_length(list.files(dir, recursive = TRUE), 0L)
})
