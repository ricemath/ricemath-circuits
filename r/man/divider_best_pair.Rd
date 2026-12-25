\name{divider_best_pair}
\alias{divider_best_pair}
\title{divider_best_pair}
\description{Calls the C function rm_circuits_divider_best_pair of ricemath-circuits.
Units: ohm.
Valid input: ratio above 0 and below 1; 0 < total_min <= total_max <= 1e15.
}
\usage{divider_best_pair(ratio, series, total_min, total_max)}
\arguments{
\item{ratio}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
\item{total_min}{An input of the function; see the units above.}
\item{total_max}{An input of the function; see the units above.}
}
\value{a named list: top: a number; bottom: a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{divider_best_pair(ratio=..., series=..., total_min=..., total_max=...)}
}
