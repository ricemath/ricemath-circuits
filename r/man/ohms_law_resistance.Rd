\name{ohms_law_resistance}
\alias{ohms_law_resistance}
\title{ohms_law_resistance}
\description{Calls the C function rm_circuits_ohms_law_resistance of ricemath-circuits.
Units: V, A -> ohm.
Valid input: voltage finite; current finite and above 0.
}
\usage{ohms_law_resistance(voltage, current)}
\arguments{
\item{voltage}{An input of the function; see the units above.}
\item{current}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{ohms_law_resistance(voltage=..., current=...)}
}
