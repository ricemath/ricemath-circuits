\name{amplitude_ratio_from_db_u}
\alias{amplitude_ratio_from_db_u}
\title{amplitude_ratio_from_db_u}
\description{Calls the C function rm_circuits_amplitude_ratio_from_db_u of ricemath-circuits.
Units: dB -> none.
Valid input: db finite; result finite.
}
\usage{amplitude_ratio_from_db_u(db)}
\arguments{
\item{db}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{amplitude_ratio_from_db_u(db=...)}
}
