\name{led_resistor}
\alias{led_resistor}
\title{led_resistor}
\description{Calls the C function rm_circuits_led_resistor of ricemath-circuits.
Units: V, V, A -> ohm.
Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
}
\usage{led_resistor(v_supply, v_forward, current_a)}
\arguments{
\item{v_supply}{An input of the function; see the units above.}
\item{v_forward}{An input of the function; see the units above.}
\item{current_a}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{led_resistor(v_supply=..., v_forward=..., current_a=...)}
}
