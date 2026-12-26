\name{wire_voltage_drop}
\alias{wire_voltage_drop}
\title{wire_voltage_drop}
\description{Calls the C function rm_circuits_wire_voltage_drop of ricemath-circuits.
Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W.
Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply.
}
\usage{wire_voltage_drop(current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit)}
\arguments{
\item{current_a}{An input of the function; see the units above.}
\item{length_m}{An input of the function; see the units above.}
\item{area_mm2}{An input of the function; see the units above.}
\item{resistivity_ohm_m}{An input of the function; see the units above.}
\item{v_supply}{An input of the function; see the units above.}
\item{circuit}{An input of the function; see the units above.}
}
\value{c(resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wire_voltage_drop(current_a=..., length_m=..., area_mm2=..., resistivity_ohm_m=..., v_supply=..., circuit=...)}
}
