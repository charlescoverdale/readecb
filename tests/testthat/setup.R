# Never read from or write to the user's own cache.
options(readecb.cache_dir = file.path(tempdir(), "readecb-tests"))
