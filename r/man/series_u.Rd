\name{series_u}
\alias{series_u}
\title{series_u}
\description{Calls the C function rm_circuits_series_u of ricemath-circuits.
Units: ohm.
Valid input: at least one value; each finite and not negative; sum finite.
}
\usage{series_u(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{series_u(values=...)}
}
