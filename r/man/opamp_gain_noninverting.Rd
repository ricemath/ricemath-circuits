\name{opamp_gain_noninverting}
\alias{opamp_gain_noninverting}
\title{opamp_gain_noninverting}
\description{Calls the C function rm_circuits_opamp_gain_noninverting of ricemath-circuits.
Units: ohm, ohm -> none.
Valid input: r_f not negative; r_g above 0.
}
\usage{opamp_gain_noninverting(r_f, r_g)}
\arguments{
\item{r_f}{An input of the function; see the units above.}
\item{r_g}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{opamp_gain_noninverting(r_f=..., r_g=...)}
}
