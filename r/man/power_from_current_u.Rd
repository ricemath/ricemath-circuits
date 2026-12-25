\name{power_from_current_u}
\alias{power_from_current_u}
\title{power_from_current_u}
\description{Calls the C function rm_circuits_power_from_current_u of ricemath-circuits.
Units: A, ohm -> W.
Valid input: current finite; resistance finite and not negative.
}
\usage{power_from_current_u(current, resistance)}
\arguments{
\item{current}{An input of the function; see the units above.}
\item{resistance}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{power_from_current_u(current=..., resistance=...)}
}
