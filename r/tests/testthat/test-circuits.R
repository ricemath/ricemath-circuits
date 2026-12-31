header_symbols <- function() {
  path <- normalizePath(file.path(test_path(), "..", "..", "..", "capi", "include", "ricemath_circuits.h"), mustWork = FALSE)
  if (!file.exists(path)) skip("header not found")
  text <- readLines(path, warn = FALSE)
  sub("^int32_t rm_circuits_(\\w+)\\(.*$", "\\1", grep("^int32_t rm_circuits_", text, value = TRUE))
}

test_that("every function of the C header has an R function", {
  symbols <- header_symbols()
  # Number forms are supplied by the R task, as the page explains.
  bases <- sub("_(f32|ratio|i64)$", "", symbols)
  symbols <- symbols[!(bases != symbols & bases %in% symbols)]
  expect_gt(length(symbols), 150)
  for (name in symbols) {
    if (name == "identity") name <- "circuits_identity"
    expect_true(is.function(get0(name, envir = asNamespace("ricemathcircuits"))), info = name)
  }
})

test_that("fixture rows give the same results as the C library", {
  replayed <- 0
  for (f in Filter(function(r) r[1] == "fn", fixture_rows())) {
    fun <- get0(if (f[2] == "identity") "circuits_identity" else f[2], envir = asNamespace("ricemathcircuits"))
    if (is.null(fun)) next
    got <- flat(do.call(fun, as.list(nums(f[3]))))
    want <- nums(f[4])
    expect_equal(length(got), length(want), info = paste(f[2], "output count"))
    expect_close(got, want, f[2])
    replayed <- replayed + 1
  }
  expect_gte(replayed, 100)
})

test_that("fixture rows of exact, slice, divider and pair give the same results", {
  rows <- fixture_rows()
  for (f in Filter(function(r) r[1] == "exact", rows)) {
    r <- parallel_exact(nums(f[2]))
    expect_equal(c(r$numerator, r$denominator), c(as.numeric(f[3]), as.numeric(f[4])))
  }
  for (f in Filter(function(r) r[1] == "slice" && r[2] %in% c("series", "parallel"), rows)) {
    expect_close(get(f[2], envir = asNamespace("ricemathcircuits"))(nums(f[3])), as.numeric(f[4]), f[2])
  }
  for (f in Filter(function(r) r[1] == "divider", rows)) {
    p <- divider_best_pair(as.numeric(f[3]), f[2], as.numeric(f[4]), as.numeric(f[5]))
    expect_equal(c(p$top, p$bottom), c(as.numeric(f[6]), as.numeric(f[7])))
  }
  for (f in Filter(function(r) r[1] == "pair" && r[4] %in% c("single", "series", "parallel"), rows)) {
    expect_equal(resistor_best_pair(as.numeric(f[3]), f[2])$kind, f[4])
  }
})

test_that("a rejected input is an R error with kind, name and reason, and R goes on", {
  err <- tryCatch(rc_cutoff_hz(r = -1, c = 1e-7), error = function(e) e)
  expect_s3_class(err, "ricemath_circuits_error")
  expect_equal(c(err$kind, err$name), c("invalid", "r"))
  expect_true(nzchar(err$reason))
  expect_error(parallel(numeric(0)), class = "ricemath_circuits_error")
  expect_error(resistor_color_code(4700, 5, 9), class = "ricemath_circuits_error")
  e2 <- tryCatch(resistor_best_pair(100, "E13"), error = function(e) e)
  expect_equal(c(e2$kind, e2$name), c("invalid", "series"))
  expect_error(parallel_exact(c(0, 1)), class = "ricemath_circuits_error")
  expect_error(series(c(1, NaN, 2)), class = "ricemath_circuits_error")
  expect_error(parallel(c(1, 2, NA)), class = "ricemath_circuits_error")
  expect_error(parallel(list(1, "x")), class = "ricemath_circuits_error")
  expect_error(rc_cutoff_hz("a", 1), class = "ricemath_circuits_error")
  expect_error(rc_cutoff_hz(1, c(2, 3)), class = "ricemath_circuits_error")
  expect_equal(rc_cutoff_hz(r = 10000, c = 1e-8), 1591.5494309189535, tolerance = 1e-12)
})

test_that("overflow, wrong length and bad names are errors of the right kind", {
  e <- tryCatch(adc_voltage(2^40, 5, 8), error = function(e) e)
  expect_s3_class(e, "ricemath_circuits_overflow_error")
  expect_equal(c(e$kind, e$name), c("overflow", "code"))
  expect_error(adc_voltage(-1, 5, 8), class = "ricemath_circuits_error")
  expect_error(adc_voltage(1.5, 5, 8), class = "ricemath_circuits_error")
  g <- tryCatch(rc_cutoff_hz_propagate(c(1, 2, 3), c(0, 0), NULL), error = function(e) e)
  expect_equal(g$kind, "length")
  expect_error(resistor_from_colors(c("red", "nonsense")), class = "ricemath_circuits_error")
  expect_error(resistor_from_mark("zz"), class = "ricemath_circuits_error")
  expect_error(bandwidth_hz_u(1, 2), class = "ricemath_circuits_error")
})

test_that("results have the documented R types", {
  expect_equal(resistor_color_code(4700, 5, 4), c("yellow", "violet", "red", "gold"))
  u <- bandwidth_hz_u(center_hz = c(1000, 10), q = c(5, 0.1))
  expect_equal(u$value, 200)
  expect_equal(u$warning, "none")
  expect_true(is.complex(impedance_rlc_series(1000, 10, 0.01, 1e-6)))
  expect_true(is.logical(is_e_series(4700, "E12")))
  expect_equal(length(e_series_values("E12")), 12)
  p <- parallel_exact(c(2, 3))
  expect_equal(c(p$numerator, p$denominator), c(6, 5))
  r <- bandwidth_hz_propagate(c(1000, 5), c(10, 0.1), matrix(c(1, 0, 0, 1), 2))
  expect_equal(r$result$value, 200)
  expect_equal(length(r$gradient), 2)
  expect_equal(resistor_from_mark("4K7"), 4700)
})
