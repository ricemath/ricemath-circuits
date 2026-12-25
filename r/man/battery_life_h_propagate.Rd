\name{battery_life_h_propagate}
\alias{battery_life_h_propagate}
\title{battery_life_h_propagate}
\description{Calls the C function rm_circuits_battery_life_h_propagate of ricemath-circuits.
Units: Ah, A -> h.
Valid input: both above 0.
}
\usage{battery_life_h_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{battery_life_h_propagate(values=..., std_devs=..., correlation=...)}
}
