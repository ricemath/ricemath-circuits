\name{resistor_from_colors}
\alias{resistor_from_colors}
\title{resistor_from_colors}
\description{Calls the C function rm_circuits_resistor_from_colors of ricemath-circuits.
Units: ohm, percent, ppm per kelvin.
Valid input: 3 to 6 bands; each colour fits its place; sixth band brown, red, orange or yellow.
}
\usage{resistor_from_colors(bands)}
\arguments{
\item{bands}{An input of the function; see the units above.}
}
\value{list(value, tolerance_percent, temp_coeff_ppm); temp_coeff_ppm is NA when there is none. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{resistor_from_colors(bands=...)}
}
