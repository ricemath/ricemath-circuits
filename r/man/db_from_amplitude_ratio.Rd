\name{db_from_amplitude_ratio}
\alias{db_from_amplitude_ratio}
\title{db_from_amplitude_ratio}
\description{Calls the C function rm_circuits_db_from_amplitude_ratio of ricemath-circuits.
Units: none -> dB.
Valid input: ratio above 0.
}
\usage{db_from_amplitude_ratio(ratio)}
\arguments{
\item{ratio}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{db_from_amplitude_ratio(ratio=...)}
}
