\name{adc_voltage_u}
\alias{adc_voltage_u}
\title{adc_voltage_u}
\description{Calls the C function rm_circuits_adc_voltage_u of ricemath-circuits.
Units: code, V, none -> V.
Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
}
\usage{adc_voltage_u(code, v_ref, bits)}
\arguments{
\item{code}{An input of the function; see the units above.}
\item{v_ref}{An input of the function; see the units above.}
\item{bits}{An input of the function; see the units above.}
}
\value{list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration". A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{adc_voltage_u(code=..., v_ref=..., bits=...)}
}
