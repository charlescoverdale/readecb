# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(readecb.cache_dir = ) may
# also hold the user's work, so there only files with the names this package
# gives them count. Names that a user might also choose are checked against
# the first line of the file.
.ecb_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("readecb", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- "^(dataflows\\.rds|[A-Z0-9_]+_.+\\.csv)$"
  files <- files[grepl(pattern, basename(files)) & !dir.exists(files)]
  check <- grepl("\\.csv$", basename(files))
  ours <- vapply(files[check], function(f) {
    head <- tryCatch(readLines(f, n = 1L, warn = FALSE), error = function(e) "")
    length(head) == 1L && grepl('^"?KEY"?,', head)
  }, logical(1L))
  c(files[!check], files[check][ours])
}

# How many other files and folders are in the cache folder.
.ecb_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.ecb_cache_files(dir))))
}

#' Clear the readecb cache
#'
#' Deletes all locally cached ECB data files. The next call to any data
#' function will re-download from the ECB Data Portal.
#'
#' In a folder set with `options(readecb.cache_dir = )`, only files that
#' readecb downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisible `NULL`.
#'
#' @family data access
#' @export
#' @examples
#' \donttest{
#' op <- options(readecb.cache_dir = file.path(tempdir(), "readecb"))
#' clear_cache()
#' options(op)
#' }
clear_cache <- function() {
  cache_dir <- ecb_cache_dir()
  if (dir.exists(cache_dir)) {
    files <- .ecb_cache_files(cache_dir)
    others <- .ecb_cache_others(cache_dir)
    if (length(files)) unlink(files, recursive = TRUE)
    cli::cli_alert_success("Cache cleared.")
    if (others > 0L) {
      cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
    }
  } else {
    cli::cli_alert_info("No cache to clear.")
  }
  invisible(NULL)
}
