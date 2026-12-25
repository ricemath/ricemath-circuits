\name{wheatstone_voltage}
\alias{wheatstone_voltage}
\title{wheatstone_voltage}
\description{Calls the C function rm_circuits_wheatstone_voltage of ricemath-circuits.
Units: V, ohm x4 -> V.
Valid input: v_in finite; each resistance finite and above 0.
}
\usage{wheatstone_voltage(v_in, r1, r2, r3, r4)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{r1}{An input of the function; see the units above.}
\item{r2}{An input of the function; see the units above.}
\item{r3}{An input of the function; see the units above.}
\item{r4}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wheatstone_voltage(v_in=..., r1=..., r2=..., r3=..., r4=...)}
}
