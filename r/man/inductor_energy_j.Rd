\name{inductor_energy_j}
\alias{inductor_energy_j}
\title{inductor_energy_j}
\description{Calls the C function rm_circuits_inductor_energy_j of ricemath-circuits.
Units: H, A -> J.
Valid input: inductance finite and not negative; current finite.
}
\usage{inductor_energy_j(inductance_h, current)}
\arguments{
\item{inductance_h}{An input of the function; see the units above.}
\item{current}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{inductor_energy_j(inductance_h=..., current=...)}
}
