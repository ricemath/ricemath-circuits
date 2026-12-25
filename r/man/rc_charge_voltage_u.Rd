\name{rc_charge_voltage_u}
\alias{rc_charge_voltage_u}
\title{rc_charge_voltage_u}
\description{Calls the C function rm_circuits_rc_charge_voltage_u of ricemath-circuits.
Units: V, ohm, F, s -> V.
Valid input: v_in finite; r and c above 0; time not negative.
}
\usage{rc_charge_voltage_u(v_in, r, c, time_s)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
\item{time_s}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_charge_voltage_u(v_in=..., r=..., c=..., time_s=...)}
}
