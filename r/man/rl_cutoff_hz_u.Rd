\name{rl_cutoff_hz_u}
\alias{rl_cutoff_hz_u}
\title{rl_cutoff_hz_u}
\description{Calls the C function rm_circuits_rl_cutoff_hz_u of ricemath-circuits.
Units: ohm, H -> Hz.
Valid input: r and inductance finite and above 0.
}
\usage{rl_cutoff_hz_u(r, inductance_h)}
\arguments{
\item{r}{An input of the function; see the units above.}
\item{inductance_h}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rl_cutoff_hz_u(r=..., inductance_h=...)}
}
