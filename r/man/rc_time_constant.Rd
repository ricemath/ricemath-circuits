\name{rc_time_constant}
\alias{rc_time_constant}
\title{rc_time_constant}
\description{Calls the C function rm_circuits_rc_time_constant of ricemath-circuits.
Units: ohm, F -> s.
Valid input: r and c finite and above 0.
}
\usage{rc_time_constant(r, c)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_time_constant(r=..., c=...)}
}
