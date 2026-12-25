\name{power_from_current}
\alias{power_from_current}
\title{power_from_current}
\description{Calls the C function rm_circuits_power_from_current of ricemath-circuits.
Units: A, ohm -> W.
Valid input: current finite; resistance finite and not negative.
}
\usage{power_from_current(current, resistance)}
\arguments{
\item{current}{An input of the function; see the units above.}
\item{resistance}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{power_from_current(current=..., resistance=...)}
}
