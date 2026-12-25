\name{db_from_amplitude_ratio_u}
\alias{db_from_amplitude_ratio_u}
\title{db_from_amplitude_ratio_u}
\description{Calls the C function rm_circuits_db_from_amplitude_ratio_u of ricemath-circuits.
Units: none -> dB.
Valid input: ratio above 0.
}
\usage{db_from_amplitude_ratio_u(ratio)}
\arguments{
\item{ratio}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{db_from_amplitude_ratio_u(ratio=...)}
}
