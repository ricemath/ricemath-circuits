\name{rc_pair_for_cutoff}
\alias{rc_pair_for_cutoff}
\title{rc_pair_for_cutoff}
\description{Calls the C function rm_circuits_rc_pair_for_cutoff of ricemath-circuits.
Units: Hz, series, F, F -> (ohm, F).
Valid input: frequency above 0; 0 < c_min_f <= c_max_f <= 1e15.
}
\usage{rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
\item{c_min_f}{An input of the function; see the units above.}
\item{c_max_f}{An input of the function; see the units above.}
}
\value{a named list: r: a number; c: a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_pair_for_cutoff(frequency_hz=..., series=..., c_min_f=..., c_max_f=...)}
}
