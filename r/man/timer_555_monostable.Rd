\name{timer_555_monostable}
\alias{timer_555_monostable}
\title{timer_555_monostable}
\description{Calls the C function rm_circuits_timer_555_monostable of ricemath-circuits.
Units: ohm, F -> s.
Valid input: r and c finite and above 0.
}
\usage{timer_555_monostable(r, c)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{timer_555_monostable(r=..., c=...)}
}
