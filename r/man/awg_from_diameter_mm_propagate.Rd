\name{awg_from_diameter_mm_propagate}
\alias{awg_from_diameter_mm_propagate}
\title{awg_from_diameter_mm_propagate}
\description{Calls the C function rm_circuits_awg_from_diameter_mm_propagate of ricemath-circuits.
Units: mm in, gauge number out.
Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
}
\usage{awg_from_diameter_mm_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{awg_from_diameter_mm_propagate(values=..., std_devs=..., correlation=...)}
}
