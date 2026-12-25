\name{adc_voltage_propagate}
\alias{adc_voltage_propagate}
\title{adc_voltage_propagate}
\description{Calls the C function rm_circuits_adc_voltage_propagate of ricemath-circuits.
Units: code, V, none -> V.
Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
}
\usage{adc_voltage_propagate(code, bits, values, std_devs, correlation = NULL)}
\arguments{
\item{code}{An input of the function; see the units above.}
\item{bits}{An input of the function; see the units above.}
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{adc_voltage_propagate(code=..., bits=..., values=..., std_devs=..., correlation=...)}
}
