\name{dbm_from_watt}
\alias{dbm_from_watt}
\title{dbm_from_watt}
\description{Calls the C function rm_circuits_dbm_from_watt of ricemath-circuits.
Units: W -> dBm.
Valid input: watt above 0.
}
\usage{dbm_from_watt(watt)}
\arguments{
\item{watt}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{dbm_from_watt(watt=...)}
}
