\name{opamp_output_difference}
\alias{opamp_output_difference}
\title{opamp_output_difference}
\description{Calls the C function rm_circuits_opamp_output_difference of ricemath-circuits.
Units: none, V, V -> V.
Valid input: all finite; result finite.
}
\usage{opamp_output_difference(gain, v_plus, v_minus)}
\arguments{
\item{gain}{An input of the function; see the units above.}
\item{v_plus}{An input of the function; see the units above.}
\item{v_minus}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{opamp_output_difference(gain=..., v_plus=..., v_minus=...)}
}
