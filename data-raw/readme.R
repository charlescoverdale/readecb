# Build README.md by running the code in README.Rmd with the installed package.
# Rscript data-raw/readme.R
#
# The example outputs are the ECB's figures on the day this runs.
op <- options(readecb.cache_dir = tempfile("readecb-readme-"))
knitr::knit("README.Rmd", "README.md", quiet = TRUE)
options(op)
lines <- readLines("README.md")
end <- which(lines == "---")[2L]
lines <- lines[-seq_len(end + 1L)]
writeLines(lines, "README.md")
