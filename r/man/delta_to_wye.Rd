\name{delta_to_wye}
\alias{delta_to_wye}
\title{delta_to_wye}
\description{Calls the C function rm_circuits_delta_to_wye of ricemath-circuits.
Units: ohm x3 -> ohm x3.
Valid input: each resistance finite and above 0.
}
\usage{delta_to_wye(r_ab, r_bc, r_ca)}
\arguments{
\item{r_ab}{An input of the function; see the units above.}
\item{r_bc}{An input of the function; see the units above.}
\item{r_ca}{An input of the function; see the units above.}
}
\value{a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{delta_to_wye(r_ab=..., r_bc=..., r_ca=...)}
}
