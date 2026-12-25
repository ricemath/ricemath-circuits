\name{reactance_inductor_u}
\alias{reactance_inductor_u}
\title{reactance_inductor_u}
\description{Calls the C function rm_circuits_reactance_inductor_u of ricemath-circuits.
Units: Hz, H -> ohm.
Valid input: frequency and inductance finite and not negative.
}
\usage{reactance_inductor_u(frequency_hz, inductance_h)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{reactance_inductor_u(frequency_hz=..., inductance_h=...)}
}
