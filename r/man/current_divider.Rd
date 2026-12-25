\name{current_divider}
\alias{current_divider}
\title{current_divider}
\description{Calls the C function rm_circuits_current_divider of ricemath-circuits.
Units: A, ohm, ohm -> A.
Valid input: i_in finite; resistances finite, not negative, not both 0.
}
\usage{current_divider(i_in, r_branch, r_other)}
\arguments{
\item{i_in}{An input of the function; see the units above.}
\item{r_branch}{An input of the function; see the units above.}
\item{r_other}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{current_divider(i_in=..., r_branch=..., r_other=...)}
}
