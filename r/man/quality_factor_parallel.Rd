\name{quality_factor_parallel}
\alias{quality_factor_parallel}
\title{quality_factor_parallel}
\description{Calls the C function rm_circuits_quality_factor_parallel of ricemath-circuits.
Units: ohm, H, F -> number.
Valid input: all finite and above 0.
}
\usage{quality_factor_parallel(r, inductance_h, capacitance_f)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
\item{capacitance_f}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{quality_factor_parallel(r=..., inductance_h=..., capacitance_f=...)}
}
