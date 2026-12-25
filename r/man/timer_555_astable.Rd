\name{timer_555_astable}
\alias{timer_555_astable}
\title{timer_555_astable}
\description{Calls the C function rm_circuits_timer_555_astable of ricemath-circuits.
Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
Valid input: ra, rb and c finite and above 0.
}
\usage{timer_555_astable(ra, rb, c)}
\arguments{
\item{ra}{An input of the function; see the units above.}
\item{rb}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{c(time_high_s, time_low_s, period_s, frequency_hz, duty). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{timer_555_astable(ra=..., rb=..., c=...)}
}
