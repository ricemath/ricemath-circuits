\name{circuits_identity}
\alias{circuits_identity}
\title{circuits_identity}
\description{Calls the C function rm_circuits_identity of ricemath-circuits.
}
\usage{circuits_identity(value)}
\arguments{
\item{value}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{circuits_identity(value=...)}
}
