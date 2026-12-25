\name{wye_to_delta}
\alias{wye_to_delta}
\title{wye_to_delta}
\description{Calls the C function rm_circuits_wye_to_delta of ricemath-circuits.
Units: ohm x3 -> ohm x3.
Valid input: each resistance finite and above 0.
}
\usage{wye_to_delta(r_a, r_b, r_c)}
\arguments{
\item{r_a}{An input of the function; see the units above.}
\item{r_b}{An input of the function; see the units above.}
\item{r_c}{An input of the function; see the units above.}
}
\value{a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{wye_to_delta(r_a=..., r_b=..., r_c=...)}
}
