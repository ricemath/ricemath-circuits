\name{wire_resistance_propagate}
\alias{wire_resistance_propagate}
\title{wire_resistance_propagate}
\description{Calls the C function rm_circuits_wire_resistance_propagate of ricemath-circuits.
Units: m, m^2, ohm m -> ohm.
Valid input: length and resistivity finite and not negative; area finite and above 0.
}
\usage{wire_resistance_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wire_resistance_propagate(values=..., std_devs=..., correlation=...)}
}
