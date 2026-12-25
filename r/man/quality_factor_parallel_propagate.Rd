\name{quality_factor_parallel_propagate}
\alias{quality_factor_parallel_propagate}
\title{quality_factor_parallel_propagate}
\description{Calls the C function rm_circuits_quality_factor_parallel_propagate of ricemath-circuits.
Units: ohm, H, F -> number.
Valid input: all finite and above 0.
}
\usage{quality_factor_parallel_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{quality_factor_parallel_propagate(values=..., std_devs=..., correlation=...)}
}
