\name{voltage_divider_loaded_u}
\alias{voltage_divider_loaded_u}
\title{voltage_divider_loaded_u}
\description{Calls the C function rm_circuits_voltage_divider_loaded_u of ricemath-circuits.
Units: V, ohm, ohm, ohm -> V.
Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
}
\usage{voltage_divider_loaded_u(v_in, r_top, r_bottom, r_load)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{r_top}{An input of the function; see the units above.}
\item{r_bottom}{An input of the function; see the units above.}
\item{r_load}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{voltage_divider_loaded_u(v_in=..., r_top=..., r_bottom=..., r_load=...)}
}
