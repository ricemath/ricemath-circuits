\name{lc_resonance_hz_u}
\alias{lc_resonance_hz_u}
\title{lc_resonance_hz_u}
\description{Calls the C function rm_circuits_lc_resonance_hz_u of ricemath-circuits.
Units: H, F -> Hz.
Valid input: both finite and above 0.
}
\usage{lc_resonance_hz_u(inductance_h, capacitance_f)}
\arguments{
\item{inductance_h}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{lc_resonance_hz_u(inductance_h=..., capacitance_f=...)}
}
