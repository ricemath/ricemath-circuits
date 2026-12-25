\name{battery_life_h}
\alias{battery_life_h}
\title{battery_life_h}
\description{Calls the C function rm_circuits_battery_life_h of ricemath-circuits.
Units: Ah, A -> h.
Valid input: both above 0.
}
\usage{battery_life_h(capacity_ah, current_a)}
\arguments{
\item{capacity_ah}{An input of the function; see the units above.}
\item{current_a}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{battery_life_h(capacity_ah=..., current_a=...)}
}
