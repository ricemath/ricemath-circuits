\name{parallel_exact}
\alias{parallel_exact}
\title{parallel_exact}
\description{Calls the C function rm_circuits_parallel_exact of ricemath-circuits.
Units: any unit of the integers -> (numerator, denominator).
Valid input: at least one value; each above 0; the fraction fits in u64.
}
\usage{parallel_exact(values)}
\arguments{
\item{values}{An input of the function; see the units above.}
}
\value{list(numerator, denominator), the exact value as a fraction. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{parallel_exact(values=...)}
}
