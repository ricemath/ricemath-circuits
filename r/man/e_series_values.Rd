\name{e_series_values}
\alias{e_series_values}
\title{e_series_values}
\description{Calls the C function rm_circuits_e_series_values of ricemath-circuits.
Units: mantissa times 100 (no unit).
Valid input: every Series.
}
\usage{e_series_values(series)}
\arguments{
\item{series}{An input of the function; see the units above.}
}
\value{an integer vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{e_series_values(series=...)}
}
