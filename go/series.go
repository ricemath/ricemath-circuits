package circuits

import (
	"math"
	"strings"
)

// Kinds of the series, colour and mark functions.
const (
	ErrOutOfRange   Kind = "out of range"
	ErrInvalid      Kind = "invalid"
	ErrNoValue      Kind = "no value"
	ErrUnavailable  Kind = "unavailable"
	seriesNearLimit      = "near_limit"
)

// seriesDigits finds the digits of a series by its name ("E3" to "E192", any case).
func seriesDigits(series string) ([]int, error) {
	d, ok := ESeriesDigits[strings.ToUpper(series)]
	if !ok {
		return nil, &Error{ErrEmpty, "series", "must be one of E3, E6, E12, E24, E48, E96, E192"}
	}
	return d, nil
}

func checkSeriesValue(value float64) error {
	if math.IsNaN(value) || math.IsInf(value, 0) {
		return &Error{ErrNotFinite, "value", "must be finite"}
	}
	if value < minSeriesValue || value > maxSeriesValue {
		return &Error{ErrOutOfRange, "value", "must be from 1e-12 to 1e15"}
	}
	return nil
}

// ESeriesValues gives the mantissa digits of a series from 100 up (the mantissa times 100).
// The error has Arg "series" for an unknown name.
func ESeriesValues(series string) ([]int, error) {
	d, err := seriesDigits(series)
	if err != nil {
		return nil, err
	}
	return append([]int(nil), d...), nil
}

// ESeriesBelow gives the largest value of the series that is at most value (any unit, from
// 1e-12 to 1e15). The error has Arg "value" or "series".
func ESeriesBelow(value float64, series string) (float64, error) {
	d, err := seriesDigits(series)
	if err != nil {
		return 0, err
	}
	if err := checkSeriesValue(value); err != nil {
		return 0, err
	}
	return seriesBelow(value, d), nil
}

// ESeriesAbove gives the smallest value of the series that is at least value (any unit, from
// 1e-12 to 1e15). The error has Arg "value" or "series".
func ESeriesAbove(value float64, series string) (float64, error) {
	d, err := seriesDigits(series)
	if err != nil {
		return 0, err
	}
	if err := checkSeriesValue(value); err != nil {
		return 0, err
	}
	return seriesAbove(value, d), nil
}

// NearestESeries gives the value of the series nearest to value by ratio; a tie gives the
// lower value. The error has Arg "value" or "series".
func NearestESeries(value float64, series string) (float64, error) {
	d, err := seriesDigits(series)
	if err != nil {
		return 0, err
	}
	if err := checkSeriesValue(value); err != nil {
		return 0, err
	}
	below, above := seriesBelow(value, d), seriesAbove(value, d)
	if value/below <= above/value {
		return below, nil
	}
	return above, nil
}

// IsESeries tells whether value is a value of the series in any decade from 1e-12 to 1e15.
// A value that is not finite, out of range, or a series that is unknown gives false.
func IsESeries(value float64, series string) bool {
	d, err := seriesDigits(series)
	if err != nil || checkSeriesValue(value) != nil {
		return false
	}
	return math.Float64bits(seriesBelow(value, d)) == math.Float64bits(value)
}

// SeriesTolerancePercent gives the usual tolerance of the series in percent (from
// spec/e_series.tsv). The error has kind ErrNoValue and Arg "series" for E3, which has none, and
// Arg "series" with kind ErrEmpty for an unknown name.
func SeriesTolerancePercent(series string) (float64, error) {
	name := strings.ToUpper(series)
	for _, s := range ESeriesTable {
		if s.Name == name {
			if math.IsNaN(s.TolerancePercent) {
				return 0, &Error{ErrNoValue, "series", "has no tolerance value"}
			}
			return s.TolerancePercent, nil
		}
	}
	_, err := seriesDigits(series)
	return 0, err
}

type plainSeries func(value float64, series string) (float64, error)

// stepPropagate is the _propagate form of a step function: the gradient is 0, and the standard
// deviation is unavailable near a step (src/series.rs step_propagate).
func stepPropagate(plain plainSeries, vals, sds []float64, corr [][]float64, series string) (Propagated, error) {
	if err := checkProp([]string{"value"}, sds, corr); err != nil {
		return Propagated{}, err
	}
	if len(vals) != 1 {
		return Propagated{}, &Error{ErrEmpty, "values", "must have one entry for each input"}
	}
	value, sd := vals[0], sds[0]
	res, err := plain(value, series)
	if err != nil {
		return Propagated{}, err
	}
	var warning *Warning
	if sd > 0 {
		lo, hi := value-2*sd, value+2*sd
		if lo < minSeriesValue || hi > maxSeriesValue {
			warning = &Warning{seriesNearLimit, "value"}
		}
		fLo, err := plain(math.Max(lo, minSeriesValue), series)
		if err != nil {
			return Propagated{}, err
		}
		fHi, err := plain(math.Min(hi, maxSeriesValue), series)
		if err != nil {
			return Propagated{}, err
		}
		if fLo != fHi {
			if math.Abs(fHi-fLo) <= sd/100 {
				warning = &Warning{seriesNearLimit, "value"}
			} else {
				return Propagated{}, &Error{ErrUnavailable, "value",
					"is within 2 standard deviations of a step of the result"}
			}
		}
	}
	return Propagated{Uncertain{res, 0, warning}, []float64{0}}, nil
}

func stepU(plain plainSeries, value Measured, series string) (Uncertain, error) {
	p, err := stepPropagate(plain, []float64{value.Value}, []float64{value.StdDev}, nil, series)
	return p.Output, err
}

// NearestESeriesU is NearestESeries for a measured value; the derivative is 0 except at the steps.
func NearestESeriesU(value Measured, series string) (Uncertain, error) {
	return stepU(NearestESeries, value, series)
}

// NearestESeriesPropagate gives the result, the gradient (always 0) and the correlation check.
func NearestESeriesPropagate(values, stdDevs []float64, correlation [][]float64, series string) (Propagated, error) {
	return stepPropagate(NearestESeries, values, stdDevs, correlation, series)
}

// ESeriesBelowU is ESeriesBelow for a measured value.
func ESeriesBelowU(value Measured, series string) (Uncertain, error) {
	return stepU(ESeriesBelow, value, series)
}

// ESeriesBelowPropagate is NearestESeriesPropagate for ESeriesBelow.
func ESeriesBelowPropagate(values, stdDevs []float64, correlation [][]float64, series string) (Propagated, error) {
	return stepPropagate(ESeriesBelow, values, stdDevs, correlation, series)
}

// ESeriesAboveU is ESeriesAbove for a measured value.
func ESeriesAboveU(value Measured, series string) (Uncertain, error) {
	return stepU(ESeriesAbove, value, series)
}

// ESeriesAbovePropagate is NearestESeriesPropagate for ESeriesAbove.
func ESeriesAbovePropagate(values, stdDevs []float64, correlation [][]float64, series string) (Propagated, error) {
	return stepPropagate(ESeriesAbove, values, stdDevs, correlation, series)
}
