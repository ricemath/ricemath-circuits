\name{opamp_bandwidth_hz_u}
\alias{opamp_bandwidth_hz_u}
\title{opamp_bandwidth_hz_u}
\description{Calls the C function rm_circuits_opamp_bandwidth_hz_u of ricemath-circuits.
Units: Hz, none -> Hz.
Valid input: both above 0.
}
\usage{opamp_bandwidth_hz_u(gain_bandwidth_hz, noise_gain)}
\arguments{
\item{gain_bandwidth_hz}{An input of the function; see the units above.}
\item{noise_gain}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{opamp_bandwidth_hz_u(gain_bandwidth_hz=..., noise_gain=...)}
}
