\name{current_divider_propagate}
\alias{current_divider_propagate}
\title{current_divider_propagate}
\description{Calls the C function rm_circuits_current_divider_propagate of ricemath-circuits.
Units: A, ohm, ohm -> A.
Valid input: i_in finite; resistances finite, not negative, not both 0.
}
\usage{current_divider_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{current_divider_propagate(values=..., std_devs=..., correlation=...)}
}
