\name{opamp_bandwidth_hz}
\alias{opamp_bandwidth_hz}
\title{opamp_bandwidth_hz}
\description{Calls the C function rm_circuits_opamp_bandwidth_hz of ricemath-circuits.
Units: Hz, none -> Hz.
Valid input: both above 0.
}
\usage{opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)}
\arguments{
\item{gain_bandwidth_hz}{An input of the function; see the units above.}
\item{noise_gain}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{opamp_bandwidth_hz(gain_bandwidth_hz=..., noise_gain=...)}
}
