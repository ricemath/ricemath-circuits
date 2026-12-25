\name{voltage_divider_loaded}
\alias{voltage_divider_loaded}
\title{voltage_divider_loaded}
\description{Calls the C function rm_circuits_voltage_divider_loaded of ricemath-circuits.
Units: V, ohm, ohm, ohm -> V.
Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
}
\usage{voltage_divider_loaded(v_in, r_top, r_bottom, r_load)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{r_top}{An input of the function; see the units above.}
\item{r_bottom}{An input of the function; see the units above.}
\item{r_load}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{voltage_divider_loaded(v_in=..., r_top=..., r_bottom=..., r_load=...)}
}
