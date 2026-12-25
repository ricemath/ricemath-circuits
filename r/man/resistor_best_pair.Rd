\name{resistor_best_pair}
\alias{resistor_best_pair}
\title{resistor_best_pair}
\description{Calls the C function rm_circuits_resistor_best_pair of ricemath-circuits.
Units: ohm.
Valid input: value finite, from 1e-12 to 1e15.
}
\usage{resistor_best_pair(value, series)}
\arguments{
\item{value}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
}
\value{list(kind, first, second, value); kind is "single", "series" or "parallel". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{resistor_best_pair(value=..., series=...)}
}
