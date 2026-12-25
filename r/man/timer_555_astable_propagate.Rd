\name{timer_555_astable_propagate}
\alias{timer_555_astable_propagate}
\title{timer_555_astable_propagate}
\description{Calls the C function rm_circuits_timer_555_astable_propagate of ricemath-circuits.
Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
Valid input: ra, rb and c finite and above 0.
}
\usage{timer_555_astable_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{timer_555_astable_propagate(values=..., std_devs=..., correlation=...)}
}
