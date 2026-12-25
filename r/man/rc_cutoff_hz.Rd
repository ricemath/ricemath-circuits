\name{rc_cutoff_hz}
\alias{rc_cutoff_hz}
\title{rc_cutoff_hz}
\description{Calls the C function rm_circuits_rc_cutoff_hz of ricemath-circuits.
Units: ohm, F -> Hz.
Valid input: r and c finite and above 0.
}
\usage{rc_cutoff_hz(r, c)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_cutoff_hz(r=..., c=...)}
}
