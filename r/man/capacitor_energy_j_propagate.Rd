\name{capacitor_energy_j_propagate}
\alias{capacitor_energy_j_propagate}
\title{capacitor_energy_j_propagate}
\description{Calls the C function rm_circuits_capacitor_energy_j_propagate of ricemath-circuits.
Units: F, V -> J.
Valid input: capacitance finite and not negative; voltage finite.
}
\usage{capacitor_energy_j_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{capacitor_energy_j_propagate(values=..., std_devs=..., correlation=...)}
}
