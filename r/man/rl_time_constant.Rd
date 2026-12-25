\name{rl_time_constant}
\alias{rl_time_constant}
\title{rl_time_constant}
\description{Calls the C function rm_circuits_rl_time_constant of ricemath-circuits.
Units: H, ohm -> s.
Valid input: inductance and r finite and above 0.
}
\usage{rl_time_constant(inductance_h, r)}
\arguments{
\item{inductance_h}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rl_time_constant(inductance_h=..., r=...)}
}
