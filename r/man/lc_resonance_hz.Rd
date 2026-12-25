\name{lc_resonance_hz}
\alias{lc_resonance_hz}
\title{lc_resonance_hz}
\description{Calls the C function rm_circuits_lc_resonance_hz of ricemath-circuits.
Units: H, F -> Hz.
Valid input: both finite and above 0.
}
\usage{lc_resonance_hz(inductance_h, capacitance_f)}
\arguments{
\item{inductance_h}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{lc_resonance_hz(inductance_h=..., capacitance_f=...)}
}
