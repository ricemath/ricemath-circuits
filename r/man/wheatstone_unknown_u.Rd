\name{wheatstone_unknown_u}
\alias{wheatstone_unknown_u}
\title{wheatstone_unknown_u}
\description{Calls the C function rm_circuits_wheatstone_unknown_u of ricemath-circuits.
Units: ohm x3 -> ohm.
Valid input: each resistance finite and above 0.
}
\usage{wheatstone_unknown_u(r1, r2, r3)}
\arguments{
\item{r1}{An input of the function; see the units above.}
\item{r2}{An input of the function; see the units above.}
\item{r3}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wheatstone_unknown_u(r1=..., r2=..., r3=...)}
}
