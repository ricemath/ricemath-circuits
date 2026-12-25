\name{wye_to_delta_propagate}
\alias{wye_to_delta_propagate}
\title{wye_to_delta_propagate}
\description{Calls the C function rm_circuits_wye_to_delta_propagate of ricemath-circuits.
Units: ohm x3 -> ohm x3.
Valid input: each resistance finite and above 0.
}
\usage{wye_to_delta_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wye_to_delta_propagate(values=..., std_devs=..., correlation=...)}
}
