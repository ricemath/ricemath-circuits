\name{rl_cutoff_hz}
\alias{rl_cutoff_hz}
\title{rl_cutoff_hz}
\description{Calls the C function rm_circuits_rl_cutoff_hz of ricemath-circuits.
Units: ohm, H -> Hz.
Valid input: r and inductance finite and above 0.
}
\usage{rl_cutoff_hz(r, inductance_h)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rl_cutoff_hz(r=..., inductance_h=...)}
}
