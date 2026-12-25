\name{wheatstone_unknown}
\alias{wheatstone_unknown}
\title{wheatstone_unknown}
\description{Calls the C function rm_circuits_wheatstone_unknown of ricemath-circuits.
Units: ohm x3 -> ohm.
Valid input: each resistance finite and above 0.
}
\usage{wheatstone_unknown(r1, r2, r3)}
\arguments{
\item{r1}{An input of the function; see the units above.}
\item{r2}{An input of the function; see the units above.}
\item{r3}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wheatstone_unknown(r1=..., r2=..., r3=...)}
}
