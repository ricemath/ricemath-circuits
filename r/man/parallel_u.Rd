\name{parallel_u}
\alias{parallel_u}
\title{parallel_u}
\description{Calls the C function rm_circuits_parallel_u of ricemath-circuits.
Units: ohm.
Valid input: at least one value; each finite and above 0.
}
\usage{parallel_u(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{parallel_u(values=...)}
}
