\name{quality_factor_parallel_u}
\alias{quality_factor_parallel_u}
\title{quality_factor_parallel_u}
\description{Calls the C function rm_circuits_quality_factor_parallel_u of ricemath-circuits.
Units: ohm, H, F -> number.
Valid input: all finite and above 0.
}
\usage{quality_factor_parallel_u(r, inductance_h, capacitance_f)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{quality_factor_parallel_u(r=..., inductance_h=..., capacitance_f=...)}
}
