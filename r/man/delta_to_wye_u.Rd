\name{delta_to_wye_u}
\alias{delta_to_wye_u}
\title{delta_to_wye_u}
\description{Calls the C function rm_circuits_delta_to_wye_u of ricemath-circuits.
Units: ohm x3 -> ohm x3.
Valid input: each resistance finite and above 0.
}
\usage{delta_to_wye_u(r_ab, r_bc, r_ca)}
\arguments{
\item{r_ab}{An input of the function; see the units above.}
\item{r_bc}{An input of the function; see the units above.}
\item{r_ca}{An input of the function; see the units above.}
}
\value{a list of list(value, std_dev, warning). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{delta_to_wye_u(r_ab=..., r_bc=..., r_ca=...)}
}
