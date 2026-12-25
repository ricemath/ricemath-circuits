\name{impedance_rlc_series_u}
\alias{impedance_rlc_series_u}
\title{impedance_rlc_series_u}
\description{Calls the C function rm_circuits_impedance_rlc_series_u of ricemath-circuits.
Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
Valid input: frequency and capacitance above 0; r and inductance not negative.
}
\usage{impedance_rlc_series_u(frequency_hz, r, inductance_h, capacitance_f)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{a list of list(value, std_dev, warning). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{impedance_rlc_series_u(frequency_hz=..., r=..., inductance_h=..., capacitance_f=...)}
}
