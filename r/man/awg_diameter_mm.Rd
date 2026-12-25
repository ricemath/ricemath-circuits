\name{awg_diameter_mm}
\alias{awg_diameter_mm}
\title{awg_diameter_mm}
\description{Calls the C function rm_circuits_awg_diameter_mm of ricemath-circuits.
Units: mm.
Valid input: gauge from -3 (4/0) to 60.
}
\usage{awg_diameter_mm(gauge)}
\arguments{
\item{gauge}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{awg_diameter_mm(gauge=...)}
}
