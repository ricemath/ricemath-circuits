\name{ohms_law_resistance_propagate}
\alias{ohms_law_resistance_propagate}
\title{ohms_law_resistance_propagate}
\description{Calls the C function rm_circuits_ohms_law_resistance_propagate of ricemath-circuits.
Units: V, A -> ohm.
Valid input: voltage finite; current finite and above 0.
}
\usage{ohms_law_resistance_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{ohms_law_resistance_propagate(values=..., std_devs=..., correlation=...)}
}
