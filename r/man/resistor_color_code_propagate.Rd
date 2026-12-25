\name{resistor_color_code_propagate}
\alias{resistor_color_code_propagate}
\title{resistor_color_code_propagate}
\description{Calls the C function rm_circuits_resistor_color_code_propagate of ricemath-circuits.
Units: ohm, percent.
Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
}
\usage{resistor_color_code_propagate(tolerance_percent, bands, values, std_devs, correlation = NULL)}
\arguments{
\item{tolerance_percent}{An input of the function; see the units above.}
\item{bands}{An input of the function; see the units above.}
\item{values}{An input of the function; see the units above.}
\item{std_devs}{An input of the function; see the units above.}
\item{correlation}{An input of the function; see the units above.}
}
\value{a named list: colors: a character vector of colour names; result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{resistor_color_code_propagate(tolerance_percent=..., bands=..., values=..., std_devs=..., correlation=...)}
}
