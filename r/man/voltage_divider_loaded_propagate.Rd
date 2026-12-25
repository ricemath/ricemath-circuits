\name{voltage_divider_loaded_propagate}
\alias{voltage_divider_loaded_propagate}
\title{voltage_divider_loaded_propagate}
\description{Calls the C function rm_circuits_voltage_divider_loaded_propagate of ricemath-circuits.
Units: V, ohm, ohm, ohm -> V.
Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
}
\usage{voltage_divider_loaded_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{voltage_divider_loaded_propagate(values=..., std_devs=..., correlation=...)}
}
