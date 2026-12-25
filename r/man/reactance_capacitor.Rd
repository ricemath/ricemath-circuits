\name{reactance_capacitor}
\alias{reactance_capacitor}
\title{reactance_capacitor}
\description{Calls the C function rm_circuits_reactance_capacitor of ricemath-circuits.
Units: Hz, F -> ohm.
Valid input: frequency and capacitance finite and above 0.
}
\usage{reactance_capacitor(frequency_hz, capacitance_f)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{reactance_capacitor(frequency_hz=..., capacitance_f=...)}
}
