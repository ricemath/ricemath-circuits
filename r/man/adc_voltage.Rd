\name{adc_voltage}
\alias{adc_voltage}
\title{adc_voltage}
\description{Calls the C function rm_circuits_adc_voltage of ricemath-circuits.
Units: code, V, none -> V.
Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
}
\usage{adc_voltage(code, v_ref, bits)}
\arguments{
\item{code}{An input of the function; see the units above.}
\item{v_ref}{An input of the function; see the units above.}
\item{bits}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{adc_voltage(code=..., v_ref=..., bits=...)}
}
