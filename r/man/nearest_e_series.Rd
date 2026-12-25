\name{nearest_e_series}
\alias{nearest_e_series}
\title{nearest_e_series}
\description{Calls the C function rm_circuits_nearest_e_series of ricemath-circuits.
Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.
}
\usage{nearest_e_series(value, series)}
\arguments{
\item{value}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{nearest_e_series(value=..., series=...)}
}
