# Reads the fixtures of the repository (tests/data/*.tsv, written by tools/oracle). They are not part of
# an installed package, so the tests that use them skip when the folder is not found.
fixture_rows <- function() {
  dir <- Sys.getenv("RICEMATH_CIRCUITS_FIXTURES", unset = "")
  if (!nzchar(dir)) dir <- normalizePath(file.path(testthat::test_path(), "..", "..", "..", "tests", "data"), mustWork = FALSE)
  files <- list.files(dir, pattern = "[.]tsv$", full.names = TRUE)
  if (length(files) == 0) testthat::skip("fixtures not found")
  rows <- list()
  for (f in sort(files)) {
    for (line in readLines(f, warn = FALSE)) {
      if (nzchar(line) && !startsWith(line, "#")) rows[[length(rows) + 1]] <- strsplit(line, "\t", fixed = TRUE)[[1]]
    }
  }
  rows
}

nums <- function(text) as.numeric(strsplit(text, " ", fixed = TRUE)[[1]])

flat <- function(x) {
  if (is.complex(x)) return(c(Re(x), Im(x), Mod(x), Arg(x)))
  if (is.list(x)) return(unlist(lapply(x, flat), use.names = FALSE))
  if (is.character(x) || is.null(x)) return(numeric(0))
  as.numeric(x)
}

expect_close <- function(got, want, what, tol = 1e-12) {
  scale <- pmax(abs(want), 5e-324)
  bad <- abs(got - want) > tol * scale
  if (any(bad)) fail(sprintf("%s: got %s, want %s", what, format(got[bad][1], digits = 17), format(want[bad][1], digits = 17)))
  else succeed()
}
