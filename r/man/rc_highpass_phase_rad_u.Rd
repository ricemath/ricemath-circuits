\name{rc_highpass_phase_rad_u}
\alias{rc_highpass_phase_rad_u}
\title{rc_highpass_phase_rad_u}
\description{Calls the C function rm_circuits_rc_highpass_phase_rad_u of ricemath-circuits.
Units: Hz, ohm, F -> rad.
Valid input: frequency finite and not negative; r and c above 0.
}
\usage{rc_highpass_phase_rad_u(frequency_hz, r, c)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_highpass_phase_rad_u(frequency_hz=..., r=..., c=...)}
}
