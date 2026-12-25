\name{bandwidth_hz_u}
\alias{bandwidth_hz_u}
\title{bandwidth_hz_u}
\description{Calls the C function rm_circuits_bandwidth_hz_u of ricemath-circuits.
Units: Hz, number -> Hz.
Valid input: both finite and above 0.
}
\usage{bandwidth_hz_u(center_hz, q)}
\arguments{
\item{center_hz}{An input of the function; see the units above.}
\item{q}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{bandwidth_hz_u(center_hz=..., q=...)}
}
