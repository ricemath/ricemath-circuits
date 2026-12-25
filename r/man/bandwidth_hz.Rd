\name{bandwidth_hz}
\alias{bandwidth_hz}
\title{bandwidth_hz}
\description{Calls the C function rm_circuits_bandwidth_hz of ricemath-circuits.
Units: Hz, number -> Hz.
Valid input: both finite and above 0.
}
\usage{bandwidth_hz(center_hz, q)}
\arguments{
\item{center_hz}{An input of the function; see the units above.}
\item{q}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{bandwidth_hz(center_hz=..., q=...)}
}
