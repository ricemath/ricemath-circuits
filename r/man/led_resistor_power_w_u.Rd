\name{led_resistor_power_w_u}
\alias{led_resistor_power_w_u}
\title{led_resistor_power_w_u}
\description{Calls the C function rm_circuits_led_resistor_power_w_u of ricemath-circuits.
Units: V, V, A -> W.
Valid input: as led_resistor.
}
\usage{led_resistor_power_w_u(v_supply, v_forward, current_a)}
\arguments{
\item{v_supply}{An input of the function; see the units above.}
\item{v_forward}{An input of the function; see the units above.}
\item{current_a}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{led_resistor_power_w_u(v_supply=..., v_forward=..., current_a=...)}
}
