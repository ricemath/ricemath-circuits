\name{reactance_capacitor_u}
\alias{reactance_capacitor_u}
\title{reactance_capacitor_u}
\description{Calls the C function rm_circuits_reactance_capacitor_u of ricemath-circuits.
Units: Hz, F -> ohm.
Valid input: frequency and capacitance finite and above 0.
}
\usage{reactance_capacitor_u(frequency_hz, capacitance_f)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{reactance_capacitor_u(frequency_hz=..., capacitance_f=...)}
}
