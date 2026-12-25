\name{led_resistor_power_w}
\alias{led_resistor_power_w}
\title{led_resistor_power_w}
\description{Calls the C function rm_circuits_led_resistor_power_w of ricemath-circuits.
Units: V, V, A -> W.
Valid input: as led_resistor.
}
\usage{led_resistor_power_w(v_supply, v_forward, current_a)}
\arguments{
\item{v_supply}{An input of the function; see the units above.}
\item{v_forward}{An input of the function; see the units above.}
\item{current_a}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{led_resistor_power_w(v_supply=..., v_forward=..., current_a=...)}
}
