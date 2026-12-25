\name{wire_resistance_u}
\alias{wire_resistance_u}
\title{wire_resistance_u}
\description{Calls the C function rm_circuits_wire_resistance_u of ricemath-circuits.
Units: m, m^2, ohm m -> ohm.
Valid input: length and resistivity finite and not negative; area finite and above 0.
}
\usage{wire_resistance_u(length_m, area_m2, resistivity_ohm_m)}
\arguments{
\item{length_m}{An input of the function; see the units above.}
\item{area_m2}{An input of the function; see the units above.}
\item{resistivity_ohm_m}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wire_resistance_u(length_m=..., area_m2=..., resistivity_ohm_m=...)}
}
