\name{tolerance}
\alias{tolerance}
\title{tolerance}
\description{Calls the C function rm_circuits_tolerance of ricemath-circuits.
Units: value in any unit; percent in percent.
Valid input: value finite; percent finite and not negative.
}
\usage{tolerance(value, percent)}
\arguments{
\item{value}{An input of the function; see the units above.}
\item{percent}{An input of the function; see the units above.}
}
\value{c(value, std_dev). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{tolerance(value=..., percent=...)}
}
