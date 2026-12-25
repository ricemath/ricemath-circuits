\name{opamp_output_difference_propagate}
\alias{opamp_output_difference_propagate}
\title{opamp_output_difference_propagate}
\description{Calls the C function rm_circuits_opamp_output_difference_propagate of ricemath-circuits.
Units: none, V, V -> V.
Valid input: all finite; result finite.
}
\usage{opamp_output_difference_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{opamp_output_difference_propagate(values=..., std_devs=..., correlation=...)}
}
