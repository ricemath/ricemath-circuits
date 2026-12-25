\name{capacitor_energy_j}
\alias{capacitor_energy_j}
\title{capacitor_energy_j}
\description{Calls the C function rm_circuits_capacitor_energy_j of ricemath-circuits.
Units: F, V -> J.
Valid input: capacitance finite and not negative; voltage finite.
}
\usage{capacitor_energy_j(capacitance_f, voltage)}
\arguments{
\item{capacitance_f}{An input of the function; see the units above.}
\item{voltage}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{capacitor_energy_j(capacitance_f=..., voltage=...)}
}
