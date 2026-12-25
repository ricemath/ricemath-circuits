\name{rc_highpass_phase_rad_propagate}
\alias{rc_highpass_phase_rad_propagate}
\title{rc_highpass_phase_rad_propagate}
\description{Calls the C function rm_circuits_rc_highpass_phase_rad_propagate of ricemath-circuits.
Units: Hz, ohm, F -> rad.
Valid input: frequency finite and not negative; r and c above 0.
}
\usage{rc_highpass_phase_rad_propagate(values, std_devs, correlation = NULL)}
\arguments{
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_highpass_phase_rad_propagate(values=..., std_devs=..., correlation=...)}
}
