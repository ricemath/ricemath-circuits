\name{ohms_law_voltage_propagate}
\alias{ohms_law_voltage_propagate}
\title{ohms_law_voltage_propagate}
\description{Calls the C function rm_circuits_ohms_law_voltage_propagate of ricemath-circuits.
Units: A, ohm -> V.
Valid input: current finite; resistance finite and not negative; result finite.
}
\usage{ohms_law_voltage_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{ohms_law_voltage_propagate(values=..., std_devs=..., correlation=...)}
}
