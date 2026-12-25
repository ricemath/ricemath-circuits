\name{amplitude_ratio_from_db}
\alias{amplitude_ratio_from_db}
\title{amplitude_ratio_from_db}
\description{Calls the C function rm_circuits_amplitude_ratio_from_db of ricemath-circuits.
Units: dB -> none.
Valid input: db finite; result finite.
}
\usage{amplitude_ratio_from_db(db)}
\arguments{
\item{db}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{amplitude_ratio_from_db(db=...)}
}
