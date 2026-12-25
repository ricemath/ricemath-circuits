\name{capacitors_series_u}
\alias{capacitors_series_u}
\title{capacitors_series_u}
\description{Calls the C function rm_circuits_capacitors_series_u of ricemath-circuits.
Units: farad.
Valid input: at least one value; each finite and above 0.
}
\usage{capacitors_series_u(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{capacitors_series_u(values=...)}
}
