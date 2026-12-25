\name{impedance_rlc_series}
\alias{impedance_rlc_series}
\title{impedance_rlc_series}
\description{Calls the C function rm_circuits_impedance_rlc_series of ricemath-circuits.
Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
Valid input: frequency and capacitance above 0; r and inductance not negative.
}
\usage{impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{a complex number (real, imag). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{impedance_rlc_series(frequency_hz=..., r=..., inductance_h=..., capacitance_f=...)}
}
