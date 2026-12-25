\name{dbm_from_watt_propagate}
\alias{dbm_from_watt_propagate}
\title{dbm_from_watt_propagate}
\description{Calls the C function rm_circuits_dbm_from_watt_propagate of ricemath-circuits.
Units: W -> dBm.
Valid input: watt above 0.
}
\usage{dbm_from_watt_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{dbm_from_watt_propagate(values=..., std_devs=..., correlation=...)}
}
