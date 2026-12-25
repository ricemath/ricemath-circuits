\name{impedance_rlc_series_propagate}
\alias{impedance_rlc_series_propagate}
\title{impedance_rlc_series_propagate}
\description{Calls the C function rm_circuits_impedance_rlc_series_propagate of ricemath-circuits.
Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
Valid input: frequency and capacitance above 0; r and inductance not negative.
}
\usage{impedance_rlc_series_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{impedance_rlc_series_propagate(values=..., std_devs=..., correlation=...)}
}
