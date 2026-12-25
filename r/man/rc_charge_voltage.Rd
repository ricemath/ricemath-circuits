\name{rc_charge_voltage}
\alias{rc_charge_voltage}
\title{rc_charge_voltage}
\description{Calls the C function rm_circuits_rc_charge_voltage of ricemath-circuits.
Units: V, ohm, F, s -> V.
Valid input: v_in finite; r and c above 0; time not negative.
}
\usage{rc_charge_voltage(v_in, r, c, time_s)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
\item{time_s}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_charge_voltage(v_in=..., r=..., c=..., time_s=...)}
}
