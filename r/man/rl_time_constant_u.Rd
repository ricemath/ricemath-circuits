\name{rl_time_constant_u}
\alias{rl_time_constant_u}
\title{rl_time_constant_u}
\description{Calls the C function rm_circuits_rl_time_constant_u of ricemath-circuits.
Units: H, ohm -> s.
Valid input: inductance and r finite and above 0.
}
\usage{rl_time_constant_u(inductance_h, r)}
\arguments{
\item{inductance_h}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rl_time_constant_u(inductance_h=..., r=...)}
}
