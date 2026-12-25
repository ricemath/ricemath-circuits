\name{db_from_amplitude_ratio_propagate}
\alias{db_from_amplitude_ratio_propagate}
\title{db_from_amplitude_ratio_propagate}
\description{Calls the C function rm_circuits_db_from_amplitude_ratio_propagate of ricemath-circuits.
Units: none -> dB.
Valid input: ratio above 0.
}
\usage{db_from_amplitude_ratio_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{db_from_amplitude_ratio_propagate(values=..., std_devs=..., correlation=...)}
}
