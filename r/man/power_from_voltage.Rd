\name{power_from_voltage}
\alias{power_from_voltage}
\title{power_from_voltage}
\description{Calls the C function rm_circuits_power_from_voltage of ricemath-circuits.
Units: V, ohm -> W.
Valid input: voltage finite; resistance finite and above 0.
}
\usage{power_from_voltage(voltage, resistance)}
\arguments{
\item{voltage}{An input of the function; see the units above.}
\item{resistance}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{power_from_voltage(voltage=..., resistance=...)}
}
