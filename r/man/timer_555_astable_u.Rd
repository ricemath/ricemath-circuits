\name{timer_555_astable_u}
\alias{timer_555_astable_u}
\title{timer_555_astable_u}
\description{Calls the C function rm_circuits_timer_555_astable_u of ricemath-circuits.
Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
Valid input: ra, rb and c finite and above 0.
}
\usage{timer_555_astable_u(ra, rb, c)}
\arguments{
\item{ra}{An input of the function; see the units above.}
\item{rb}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{a list of list(value, std_dev, warning). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{timer_555_astable_u(ra=..., rb=..., c=...)}
}
