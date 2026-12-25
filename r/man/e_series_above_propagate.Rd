\name{e_series_above_propagate}
\alias{e_series_above_propagate}
\title{e_series_above_propagate}
\description{Calls the C function rm_circuits_e_series_above_propagate of ricemath-circuits.
Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.
}
\usage{e_series_above_propagate(series, values, std_devs, correlation = NULL)}
\arguments{
\item{series}{An input of the function; see the units above.}
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{e_series_above_propagate(series=..., values=..., std_devs=..., correlation=...)}
}
