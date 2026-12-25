\name{timer_555_parts}
\alias{timer_555_parts}
\title{timer_555_parts}
\description{Calls the C function rm_circuits_timer_555_parts of ricemath-circuits.
Units: Hz, none, series, F -> ohm, ohm.
Valid input: frequency_hz and c above 0; duty above 1/2 and below 1.
}
\usage{timer_555_parts(frequency_hz, duty, series, c)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{duty}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{a named list: ra: a number; rb: a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{timer_555_parts(frequency_hz=..., duty=..., series=..., c=...)}
}
