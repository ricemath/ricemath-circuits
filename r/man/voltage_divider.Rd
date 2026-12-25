\name{voltage_divider}
\alias{voltage_divider}
\title{voltage_divider}
\description{Calls the C function rm_circuits_voltage_divider of ricemath-circuits.
Units: V, ohm, ohm -> V.
Valid input: v_in finite; resistances finite, not negative, not both 0.
}
\usage{voltage_divider(v_in, r_top, r_bottom)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{r_top}{An input of the function; see the units above.}
\item{r_bottom}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{voltage_divider(v_in=..., r_top=..., r_bottom=...)}
}
