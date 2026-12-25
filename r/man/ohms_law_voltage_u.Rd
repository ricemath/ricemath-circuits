\name{ohms_law_voltage_u}
\alias{ohms_law_voltage_u}
\title{ohms_law_voltage_u}
\description{Calls the C function rm_circuits_ohms_law_voltage_u of ricemath-circuits.
Units: A, ohm -> V.
Valid input: current finite; resistance finite and not negative; result finite.
}
\usage{ohms_law_voltage_u(current, resistance)}
\arguments{
\item{current}{An input of the function; see the units above.}
\item{resistance}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{ohms_law_voltage_u(current=..., resistance=...)}
}
