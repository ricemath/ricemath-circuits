\name{e_series_above}
\alias{e_series_above}
\title{e_series_above}
\description{Calls the C function rm_circuits_e_series_above of ricemath-circuits.
Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.
}
\usage{e_series_above(value, series)}
\arguments{
\item{value}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{e_series_above(value=..., series=...)}
}
