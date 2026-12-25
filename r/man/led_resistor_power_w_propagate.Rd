\name{led_resistor_power_w_propagate}
\alias{led_resistor_power_w_propagate}
\title{led_resistor_power_w_propagate}
\description{Calls the C function rm_circuits_led_resistor_power_w_propagate of ricemath-circuits.
Units: V, V, A -> W.
Valid input: as led_resistor.
}
\usage{led_resistor_power_w_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{led_resistor_power_w_propagate(values=..., std_devs=..., correlation=...)}
}
