\name{rc_time_constant_propagate}
\alias{rc_time_constant_propagate}
\title{rc_time_constant_propagate}
\description{Calls the C function rm_circuits_rc_time_constant_propagate of ricemath-circuits.
Units: ohm, F -> s.
Valid input: r and c finite and above 0.
}
\usage{rc_time_constant_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_time_constant_propagate(values=..., std_devs=..., correlation=...)}
}
