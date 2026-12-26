\name{led_resistor_from_e_series}
\alias{led_resistor_from_e_series}
\title{led_resistor_from_e_series}
\description{Calls the C function rm_circuits_led_resistor_from_e_series of ricemath-circuits.
Units: V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio.
Valid input: all finite; v_forward not negative; current_a above 0; leds_in_series 1 to 1000; leds_in_series times v_forward below v_supply.
}
\usage{led_resistor_from_e_series(v_supply, v_forward, current_a, leds_in_series, series)}
\arguments{
\item{v_supply}{An input of the function; see the units above.}
\item{v_forward}{An input of the function; see the units above.}
\item{current_a}{An input of the function; see the units above.}
\item{leds_in_series}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
}
\value{c(exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{led_resistor_from_e_series(v_supply=..., v_forward=..., current_a=..., leds_in_series=..., series=...)}
}
