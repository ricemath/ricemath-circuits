\name{reactance_inductor}
\alias{reactance_inductor}
\title{reactance_inductor}
\description{Calls the C function rm_circuits_reactance_inductor of ricemath-circuits.
Units: Hz, H -> ohm.
Valid input: frequency and inductance finite and not negative.
}
\usage{reactance_inductor(frequency_hz, inductance_h)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{reactance_inductor(frequency_hz=..., inductance_h=...)}
}
