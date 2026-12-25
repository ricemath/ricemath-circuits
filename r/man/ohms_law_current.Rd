\name{ohms_law_current}
\alias{ohms_law_current}
\title{ohms_law_current}
\description{Calls the C function rm_circuits_ohms_law_current of ricemath-circuits.
Units: V, ohm -> A.
Valid input: voltage finite; resistance finite and above 0.
}
\usage{ohms_law_current(voltage, resistance)}
\arguments{
\item{voltage}{An input of the function; see the units above.}
\item{resistance}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{ohms_law_current(voltage=..., resistance=...)}
}
