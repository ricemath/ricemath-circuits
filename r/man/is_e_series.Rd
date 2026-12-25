\name{is_e_series}
\alias{is_e_series}
\title{is_e_series}
\description{Calls the C function rm_circuits_is_e_series of ricemath-circuits.
Units: any unit.
Valid input: any f64; false outside 1e-12 to 1e15.
}
\usage{is_e_series(value, series)}
\arguments{
\item{value}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
}
\value{TRUE or FALSE. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{is_e_series(value=..., series=...)}
}
