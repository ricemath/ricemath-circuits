\name{nearest_e_series_u}
\alias{nearest_e_series_u}
\title{nearest_e_series_u}
\description{Calls the C function rm_circuits_nearest_e_series_u of ricemath-circuits.
Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.
}
\usage{nearest_e_series_u(value, series)}
\arguments{
\item{value}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{nearest_e_series_u(value=..., series=...)}
}
