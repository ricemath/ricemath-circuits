\name{amplitude_ratio_from_db_propagate}
\alias{amplitude_ratio_from_db_propagate}
\title{amplitude_ratio_from_db_propagate}
\description{Calls the C function rm_circuits_amplitude_ratio_from_db_propagate of ricemath-circuits.
Units: dB -> none.
Valid input: db finite; result finite.
}
\usage{amplitude_ratio_from_db_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{amplitude_ratio_from_db_propagate(values=..., std_devs=..., correlation=...)}
}
