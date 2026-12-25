\name{awg_area_mm2}
\alias{awg_area_mm2}
\title{awg_area_mm2}
\description{Calls the C function rm_circuits_awg_area_mm2 of ricemath-circuits.
Units: mm^2.
Valid input: gauge from -3 (4/0) to 60.
}
\usage{awg_area_mm2(gauge)}
\arguments{
\item{gauge}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{awg_area_mm2(gauge=...)}
}
