\name{divider_from_e_series}
\alias{divider_from_e_series}
\title{divider_from_e_series}
\description{Calls the C function rm_circuits_divider_from_e_series of ricemath-circuits.
Units: V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source).
Valid input: all finite; v_in above 0; v_out above 0 and below v_in; 0 < total_min <= total_max <= 1e15.
}
\usage{divider_from_e_series(v_in, v_out, series, total_min, total_max)}
\arguments{
\item{v_in}{An input of the function; see the units above.}
\item{v_out}{An input of the function; see the units above.}
\item{series}{An input of the function; see the units above.}
\item{total_min}{An input of the function; see the units above.}
\item{total_max}{An input of the function; see the units above.}
}
\value{c(r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm). A rejected input stops with an error of class ricemath_circuits_error (fields kind, name and reason).}
\examples{
\dontrun{divider_from_e_series(v_in=..., v_out=..., series=..., total_min=..., total_max=...)}
}
