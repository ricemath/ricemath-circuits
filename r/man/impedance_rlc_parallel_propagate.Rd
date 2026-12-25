\name{impedance_rlc_parallel_propagate}
\alias{impedance_rlc_parallel_propagate}
\title{impedance_rlc_parallel_propagate}
\description{Calls the C function rm_circuits_impedance_rlc_parallel_propagate of ricemath-circuits.
Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
Valid input: all four above 0.
}
\usage{impedance_rlc_parallel_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{impedance_rlc_parallel_propagate(values=..., std_devs=..., correlation=...)}
}
