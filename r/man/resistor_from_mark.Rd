\name{resistor_from_mark}
\alias{resistor_from_mark}
\title{resistor_from_mark}
\description{Calls the C function rm_circuits_resistor_from_mark of ricemath-circuits.
Units: ohm.
Valid input: 3 or 4 characters, digits and at most one of R, K, M.
}
\usage{resistor_from_mark(text)}
\arguments{
\item{text}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{resistor_from_mark(text=...)}
}
