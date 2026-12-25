\name{delta_to_wye_propagate}
\alias{delta_to_wye_propagate}
\title{delta_to_wye_propagate}
\description{Calls the C function rm_circuits_delta_to_wye_propagate of ricemath-circuits.
Units: ohm x3 -> ohm x3.
Valid input: each resistance finite and above 0.
}
\usage{delta_to_wye_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{delta_to_wye_propagate(values=..., std_devs=..., correlation=...)}
}
