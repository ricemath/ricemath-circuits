\name{rc_lowpass_gain}
\alias{rc_lowpass_gain}
\title{rc_lowpass_gain}
\description{Calls the C function rm_circuits_rc_lowpass_gain of ricemath-circuits.
Units: Hz, ohm, F -> number.
Valid input: frequency finite and not negative; r and c above 0.
}
\usage{rc_lowpass_gain(frequency_hz, r, c)}
\arguments{
\item{frequency_hz}{An input of the function; see the units above.}
\item{r}{An input of the function; see the units above.}
\item{c}{An input of the function; see the units above.}
}
\value{a number. A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{rc_lowpass_gain(frequency_hz=..., r=..., c=...)}
}
