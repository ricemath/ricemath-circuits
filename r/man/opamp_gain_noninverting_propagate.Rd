\name{opamp_gain_noninverting_propagate}
\alias{opamp_gain_noninverting_propagate}
\title{opamp_gain_noninverting_propagate}
\description{Calls the C function rm_circuits_opamp_gain_noninverting_propagate of ricemath-circuits.
Units: ohm, ohm -> none.
Valid input: r_f not negative; r_g above 0.
}
\usage{opamp_gain_noninverting_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{opamp_gain_noninverting_propagate(values=..., std_devs=..., correlation=...)}
}
