\name{adc_code}
\alias{adc_code}
\title{adc_code}
\description{Calls the C function rm_circuits_adc_code of ricemath-circuits.
Units: V, V, none -> code.
Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24.
}
\usage{adc_code(v_in, v_ref, bits)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{v_ref}{An input of the function; see the units above.}
\item{bits}{An input of the function; see the units above.}
}
\value{a whole number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{adc_code(v_in=..., v_ref=..., bits=...)}
}
