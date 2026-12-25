\name{series_tolerance_percent}
\alias{series_tolerance_percent}
\title{series_tolerance_percent}
\description{Calls the C function rm_circuits_series_tolerance_percent of ricemath-circuits.
Units: percent.
Valid input: every Series but E3.
}
\usage{series_tolerance_percent(series)}
\arguments{
\item{series}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{series_tolerance_percent(series=...)}
}
