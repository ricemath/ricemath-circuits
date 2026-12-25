\name{series}
\alias{series}
\title{series}
\description{Calls the C function rm_circuits_series of ricemath-circuits.
Units: ohm.
Valid input: at least one value; each finite and not negative; sum finite.
}
\usage{series(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{series(values=...)}
}
