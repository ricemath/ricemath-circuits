\name{parallel}
\alias{parallel}
\title{parallel}
\description{Calls the C function rm_circuits_parallel of ricemath-circuits.
Units: ohm.
Valid input: at least one value; each finite and above 0.
}
\usage{parallel(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{parallel(values=...)}
}
