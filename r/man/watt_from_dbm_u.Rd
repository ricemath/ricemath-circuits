\name{watt_from_dbm_u}
\alias{watt_from_dbm_u}
\title{watt_from_dbm_u}
\description{Calls the C function rm_circuits_watt_from_dbm_u of ricemath-circuits.
Units: dBm -> W.
Valid input: dbm finite; result finite.
}
\usage{watt_from_dbm_u(dbm)}
\arguments{
\item{dbm}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{watt_from_dbm_u(dbm=...)}
}
