\name{awg_from_diameter_mm}
\alias{awg_from_diameter_mm}
\title{awg_from_diameter_mm}
\description{Calls the C function rm_circuits_awg_from_diameter_mm of ricemath-circuits.
Units: mm in, gauge number out.
Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
}
\usage{awg_from_diameter_mm(diameter_mm)}
\arguments{
\item{diameter_mm}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{awg_from_diameter_mm(diameter_mm=...)}
}
