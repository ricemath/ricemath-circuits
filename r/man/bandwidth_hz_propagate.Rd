\name{bandwidth_hz_propagate}
\alias{bandwidth_hz_propagate}
\title{bandwidth_hz_propagate}
\description{Calls the C function rm_circuits_bandwidth_hz_propagate of ricemath-circuits.
Units: Hz, number -> Hz.
Valid input: both finite and above 0.
}
\usage{bandwidth_hz_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{bandwidth_hz_propagate(values=..., std_devs=..., correlation=...)}
}
