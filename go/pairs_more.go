package circuits

import "math"

// seriesNeighbours gives the series values below and above target, clamped to the series range.
func seriesNeighbours(target float64, digits []int) [2]float64 {
	t := math.Min(math.Max(target, minSeriesValue), maxSeriesValue)
	return [2]float64{seriesBelow(t, digits), seriesAbove(t, digits)}
}

func eachSeriesValue(digits []int, f func(v float64)) {
	for exp := minSeriesExp; exp <= maxSeriesExp; exp++ {
		for _, d := range digits {
			if v := seriesScale(d, exp); v >= minSeriesValue && v <= maxSeriesValue {
				f(v)
			}
		}
	}
}

// DividerBestPair gives the top and bottom resistors (ohm) of a series with
// bottom / (top + bottom) nearest to ratio (above 0, below 1), with the total from totalMin to
// totalMax (ohm). An equal error takes the smaller total, then the smaller top. The error has
// Arg "ratio", "total_min", "total_max" or "series"; "total_min" when no pair has a total in range.
func DividerBestPair(ratio float64, series string, totalMin, totalMax float64) (top, bottom float64, err error) {
	if !(ratio > 0 && ratio < 1) {
		return 0, 0, &Error{ErrOutOfRange, "ratio", "must be finite, above 0 and below 1"}
	}
	if !(totalMin > 0) || math.IsInf(totalMin, 0) {
		return 0, 0, rangeError("total_min", totalMin, "must be finite and above 0")
	}
	if !(totalMax >= totalMin && totalMax <= maxSeriesValue) {
		return 0, 0, rangeError("total_max", totalMax, "must be finite, at least total_min and at most 1e15")
	}
	digits, err := seriesDigits(series)
	if err != nil {
		return 0, 0, err
	}
	var bestErr, bestTotal float64
	found := false
	eachSeriesValue(digits, func(rb float64) {
		lo := math.Max(totalMin-rb, minSeriesValue)
		hi := math.Min(totalMax-rb, maxSeriesValue)
		if hi < lo {
			return
		}
		ideal := rb * (1 - ratio) / ratio
		near := seriesNeighbours(math.Min(math.Max(ideal, lo), hi), digits)
		cands := []float64{near[0], near[1], seriesNeighbours(lo, digits)[1], seriesNeighbours(hi, digits)[0]}
		for _, rt := range cands {
			total := rt + rb
			if total < totalMin || total > totalMax {
				continue
			}
			e := math.Abs(rb/total-ratio) / ratio
			better := !found || e < bestErr-pairEqual ||
				(math.Abs(e-bestErr) <= pairEqual && (total < bestTotal || (total == bestTotal && rt < top)))
			if better {
				bestErr, bestTotal, top, bottom, found = e, total, rt, rb, true
			}
		}
	})
	if !found {
		return 0, 0, &Error{ErrEmpty, "total_min", "leaves no pair of series values with a total in range"}
	}
	return top, bottom, nil
}

// PairKind tells how a ResistorPair joins its parts.
type PairKind int

// The kinds of a pair, with the numbers of the C interface.
const (
	PairSingle PairKind = iota
	PairSeries
	PairParallel
)

// ResistorPair is one part, or two parts in series or in parallel, with the joined value (ohm).
// For a single part Second is 0; otherwise First is at most Second.
type ResistorPair struct {
	Kind          PairKind
	First, Second float64
	Value         float64
}

// ResistorBestPair gives the single part or the pair (series or parallel) of series values
// with a value nearest to value (from 1e-12 to 1e15 ohm) by ratio. An equal error takes the
// kind in the order single, series, parallel, then the smaller first and second part. The
// error has Arg "value" or "series".
func ResistorBestPair(value float64, series string) (ResistorPair, error) {
	if err := checkSeriesValue(value); err != nil {
		return ResistorPair{}, err
	}
	digits, err := seriesDigits(series)
	if err != nil {
		return ResistorPair{}, err
	}
	var best ResistorPair
	bestErr := 0.0
	found := false
	offer := func(kind PairKind, x, y float64) {
		first, second := x, y
		if kind != PairSingle && y < x {
			first, second = y, x
		}
		var got float64
		switch kind {
		case PairSingle:
			got = first
		case PairSeries:
			got = first + second
		default:
			got = first * second / (first + second)
		}
		if kind == PairSingle {
			second = 0
		}
		e := math.Abs(got/value - 1)
		better := !found || e < bestErr-pairEqual
		if !better && math.Abs(e-bestErr) <= pairEqual {
			better = pairLess(kind, first, second, best)
		}
		if better {
			best, bestErr, found = ResistorPair{kind, first, second, got}, e, true
		}
	}
	for _, v := range seriesNeighbours(value, digits) {
		offer(PairSingle, v, 0)
	}
	eachSeriesValue(digits, func(a float64) {
		if a < value {
			for _, b := range seriesNeighbours(value-a, digits) {
				offer(PairSeries, a, b)
			}
		}
		if a > value {
			for _, b := range seriesNeighbours(a*value/(a-value), digits) {
				offer(PairParallel, a, b)
			}
		}
	})
	if !found {
		return ResistorPair{}, &Error{ErrEmpty, "value", "has no pair of series values"}
	}
	return best, nil
}

// pairLess orders candidates by kind, then first, then second.
func pairLess(kind PairKind, first, second float64, b ResistorPair) bool {
	if kind != b.Kind {
		return kind < b.Kind
	}
	if first != b.First {
		return first < b.First
	}
	return second < b.Second
}
