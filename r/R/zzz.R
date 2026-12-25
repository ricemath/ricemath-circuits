# Support code of the package (not generated).

.onLoad <- function(libname, pkgname) {
  .Call(C_rm_set_env, environment(.rm_signal))
  invisible(NULL)
}

# Called from C when the library rejects an input. Stops with an error of class ricemath_circuits_error.
.rm_signal <- function(status, name, reason) {
  kinds <- c("invalid", "length", "overflow", "null", "internal")
  kind <- if (status >= 1 && status <= 5) kinds[status] else "internal"
  classes <- c("ricemath_circuits_error", "error", "condition")
  if (kind == "overflow") classes <- c("ricemath_circuits_overflow_error", classes)
  message <- if (nzchar(name)) paste0(kind, ": ", name, ": ", reason) else paste0(kind, ": ", reason)
  stop(structure(class = classes, list(message = message, call = NULL, kind = kind, name = name, reason = reason)))
}

# A correlation matrix is written row by row; a plain vector is already flat.
.rm_corr <- function(correlation) {
  if (is.null(correlation)) return(NULL)
  if (is.matrix(correlation)) return(as.numeric(t(correlation)))
  correlation
}
