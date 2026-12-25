\name{timer_555_monostable_u}
\alias{timer_555_monostable_u}
\title{timer_555_monostable_u}
\description{Calls the C function rm_circuits_timer_555_monostable_u of ricemath-circuits.
Units: ohm, F -> s.
Valid input: r and c finite and above 0.
}
\usage{timer_555_monostable_u(r, c)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{timer_555_monostable_u(r=..., c=...)}
}
