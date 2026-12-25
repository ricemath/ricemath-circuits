\name{current_divider_u}
\alias{current_divider_u}
\title{current_divider_u}
\description{Calls the C function rm_circuits_current_divider_u of ricemath-circuits.
Units: A, ohm, ohm -> A.
Valid input: i_in finite; resistances finite, not negative, not both 0.
}
\usage{current_divider_u(i_in, r_branch, r_other)}
\arguments{
\item{i_in}{An input of the function; see the units above.}
\item{r_branch}{An input of the function; see the units above.}
\item{r_other}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{current_divider_u(i_in=..., r_branch=..., r_other=...)}
}
