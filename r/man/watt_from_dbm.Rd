\name{watt_from_dbm}
\alias{watt_from_dbm}
\title{watt_from_dbm}
\description{Calls the C function rm_circuits_watt_from_dbm of ricemath-circuits.
Units: dBm -> W.
Valid input: dbm finite; result finite.
}
\usage{watt_from_dbm(dbm)}
\arguments{
\item{dbm}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{watt_from_dbm(dbm=...)}
}
