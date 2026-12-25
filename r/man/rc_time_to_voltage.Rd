\name{rc_time_to_voltage}
\alias{rc_time_to_voltage}
\title{rc_time_to_voltage}
\description{Calls the C function rm_circuits_rc_time_to_voltage of ricemath-circuits.
Units: V, ohm, F, V -> s.
Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
}
\usage{rc_time_to_voltage(v_in, r, c, v_target)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
\item{v_target}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_time_to_voltage(v_in=..., r=..., c=..., v_target=...)}
}
