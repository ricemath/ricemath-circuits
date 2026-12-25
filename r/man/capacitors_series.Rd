\name{capacitors_series}
\alias{capacitors_series}
\title{capacitors_series}
\description{Calls the C function rm_circuits_capacitors_series of ricemath-circuits.
Units: farad.
Valid input: at least one value; each finite and above 0.
}
\usage{capacitors_series(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{capacitors_series(values=...)}
}
