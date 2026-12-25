\name{rl_time_constant_propagate}
\alias{rl_time_constant_propagate}
\title{rl_time_constant_propagate}
\description{Calls the C function rm_circuits_rl_time_constant_propagate of ricemath-circuits.
Units: H, ohm -> s.
Valid input: inductance and r finite and above 0.
}
\usage{rl_time_constant_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rl_time_constant_propagate(values=..., std_devs=..., correlation=...)}
}
