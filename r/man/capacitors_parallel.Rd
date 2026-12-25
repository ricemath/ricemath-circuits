\name{capacitors_parallel}
\alias{capacitors_parallel}
\title{capacitors_parallel}
\description{Calls the C function rm_circuits_capacitors_parallel of ricemath-circuits.
Units: farad.
Valid input: at least one value; each finite and not negative.
}
\usage{capacitors_parallel(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{capacitors_parallel(values=...)}
}
