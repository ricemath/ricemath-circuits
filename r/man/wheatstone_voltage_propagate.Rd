\name{wheatstone_voltage_propagate}
\alias{wheatstone_voltage_propagate}
\title{wheatstone_voltage_propagate}
\description{Calls the C function rm_circuits_wheatstone_voltage_propagate of ricemath-circuits.
Units: V, ohm x4 -> V.
Valid input: v_in finite; each resistance finite and above 0.
}
\usage{wheatstone_voltage_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wheatstone_voltage_propagate(values=..., std_devs=..., correlation=...)}
}
