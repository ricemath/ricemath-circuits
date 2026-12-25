\name{awg_from_diameter_mm_u}
\alias{awg_from_diameter_mm_u}
\title{awg_from_diameter_mm_u}
\description{Calls the C function rm_circuits_awg_from_diameter_mm_u of ricemath-circuits.
Units: mm in, gauge number out.
Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
}
\usage{awg_from_diameter_mm_u(diameter_mm)}
\arguments{
\item{diameter_mm}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{awg_from_diameter_mm_u(diameter_mm=...)}
}
