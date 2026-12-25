\name{capacitor_from_mark}
\alias{capacitor_from_mark}
\title{capacitor_from_mark}
\description{Calls the C function rm_circuits_capacitor_from_mark of ricemath-circuits.
Units: picofarad.
Valid input: 1 to 4 characters, digits and at most one of p, R, n, u.
}
\usage{capacitor_from_mark(text)}
\arguments{
\item{text}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{capacitor_from_mark(text=...)}
}
