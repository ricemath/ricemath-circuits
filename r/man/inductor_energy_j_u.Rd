\name{inductor_energy_j_u}
\alias{inductor_energy_j_u}
\title{inductor_energy_j_u}
\description{Calls the C function rm_circuits_inductor_energy_j_u of ricemath-circuits.
Units: H, A -> J.
Valid input: inductance finite and not negative; current finite.
}
\usage{inductor_energy_j_u(inductance_h, current)}
\arguments{
\item{inductance_h}{An input of the function; see the units above.}
\item{current}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{inductor_energy_j_u(inductance_h=..., current=...)}
}
