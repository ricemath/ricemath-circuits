\name{opamp_output_difference_u}
\alias{opamp_output_difference_u}
\title{opamp_output_difference_u}
\description{Calls the C function rm_circuits_opamp_output_difference_u of ricemath-circuits.
Units: none, V, V -> V.
Valid input: all finite; result finite.
}
\usage{opamp_output_difference_u(gain, v_plus, v_minus)}
\arguments{
\item{gain}{An input of the function; see the units above.}
\item{v_plus}{An input of the function; see the units above.}
\item{v_minus}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{opamp_output_difference_u(gain=..., v_plus=..., v_minus=...)}
}
