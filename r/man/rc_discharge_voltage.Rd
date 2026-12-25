\name{rc_discharge_voltage}
\alias{rc_discharge_voltage}
\title{rc_discharge_voltage}
\description{Calls the C function rm_circuits_rc_discharge_voltage of ricemath-circuits.
Units: V, ohm, F, s -> V.
Valid input: v_start finite; r and c above 0; time not negative.
}
\usage{rc_discharge_voltage(v_start, r, c, time_s)}
\arguments{
\item{v_start}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
\item{time_s}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_discharge_voltage(v_start=..., r=..., c=..., time_s=...)}
}
