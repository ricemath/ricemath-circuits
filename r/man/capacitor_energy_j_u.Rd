\name{capacitor_energy_j_u}
\alias{capacitor_energy_j_u}
\title{capacitor_energy_j_u}
\description{Calls the C function rm_circuits_capacitor_energy_j_u of ricemath-circuits.
Units: F, V -> J.
Valid input: capacitance finite and not negative; voltage finite.
}
\usage{capacitor_energy_j_u(capacitance_f, voltage)}
\arguments{
\item{capacitance_f}{An input of the function; see the units above.}
\item{voltage}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{capacitor_energy_j_u(capacitance_f=..., voltage=...)}
}
