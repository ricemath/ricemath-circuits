\name{wire_resistance}
\alias{wire_resistance}
\title{wire_resistance}
\description{Calls the C function rm_circuits_wire_resistance of ricemath-circuits.
Units: m, m^2, ohm m -> ohm.
Valid input: length and resistivity finite and not negative; area finite and above 0.
}
\usage{wire_resistance(length_m, area_m2, resistivity_ohm_m)}
\arguments{
\item{length_m}{An input of the function; see the units above.}
\item{area_m2}{An input of the function; see the units above.}
\item{resistivity_ohm_m}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wire_resistance(length_m=..., area_m2=..., resistivity_ohm_m=...)}
}
