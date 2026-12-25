\name{dbm_from_watt_u}
\alias{dbm_from_watt_u}
\title{dbm_from_watt_u}
\description{Calls the C function rm_circuits_dbm_from_watt_u of ricemath-circuits.
Units: W -> dBm.
Valid input: watt above 0.
}
\usage{dbm_from_watt_u(watt)}
\arguments{
\item{watt}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{dbm_from_watt_u(watt=...)}
}
