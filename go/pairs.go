package circuits

import (
	"math"
	"strings"
)

const (
	minSeriesExp   = -12
	maxSeriesExp   = 15
	minSeriesValue = 1.0 / 1e12
	maxSeriesValue = 1e15
	pairEqual      = 1.0 / 1e15
)

// pow10 is 10 to the power k by repeated multiplication, exact up to 22.
func pow10(k int) float64 {
	x := 1.0
	for i := 0; i < k; i++ {
		x *= 10
	}
	return x
}

// seriesScale is digits / 100 * 10^exp with one rounding (src/series.rs scale).
func seriesScale(digits, exp int) float64 {
	if exp >= 2 {
		return float64(digits) * pow10(exp-2)
	}
	return float64(digits) / pow10(2-exp)
}

func seriesDecade(value float64) int {
	exp := minSeriesExp
	for exp < maxSeriesExp && seriesScale(100, exp+1) <= value {
		exp++
	}
	return exp
}

func seriesBelow(value float64, digits []int) float64 {
	exp := seriesDecade(value)
	best := seriesScale(100, exp)
	for _, d := range digits {
		if c := seriesScale(d, exp); c <= value {
			best = c
		}
	}
	return best
}

func seriesAbove(value float64, digits []int) float64 {
	exp := seriesDecade(value)
	for _, d := range digits {
		if c := seriesScale(d, exp); c >= value {
			return c
		}
	}
	return seriesScale(100, exp+1)
}

// RcPair is the resistor and the capacitor of an RC pair.
type RcPair struct {
	R float64 // ohm
	C float64 // farad
}

// RcPairForCutoff gives the resistor (ohm) and the capacitor (farad) of an E series with the
// cutoff 1 / (2 pi R C) nearest to frequencyHz (hertz). series is a name of the E series
// table ("E3" to "E192"); the capacitor is from cMinF to cMaxF (farad). An equal error takes
// the smaller capacitor, then the smaller resistor. The error has Arg "series" for an unknown
// name, "frequency_hz", "c_min_f" or "c_max_f"; "c_min_f" (kind empty) when no series value
// is in the range.
func RcPairForCutoff(frequencyHz float64, series string, cMinF, cMaxF float64) (RcPair, error) {
	if !(frequencyHz > 0) || math.IsInf(frequencyHz, 0) {
		return RcPair{}, rangeError("frequency_hz", frequencyHz, "must be finite and above 0")
	}
	if !(cMinF > 0) || math.IsInf(cMinF, 0) {
		return RcPair{}, rangeError("c_min_f", cMinF, "must be finite and above 0")
	}
	if !(cMaxF >= cMinF && cMaxF <= maxSeriesValue) {
		return RcPair{}, rangeError("c_max_f", cMaxF, "must be finite, at least c_min_f and at most 1e15")
	}
	digits, ok := ESeriesDigits[strings.ToUpper(series)]
	if !ok {
		return RcPair{}, &Error{ErrEmpty, "series", "must be one of E3, E6, E12, E24, E48, E96, E192"}
	}
	var best RcPair
	bestErr := math.NaN()
	found := false
	for exp := minSeriesExp; exp <= maxSeriesExp; exp++ {
		for _, d := range digits {
			c := seriesScale(d, exp)
			if c < minSeriesValue || c > maxSeriesValue || c < cMinF || c > cMaxF {
				continue
			}
			ideal := 1 / (2 * math.Pi * frequencyHz * c)
			if math.IsNaN(ideal) || math.IsInf(ideal, 0) {
				continue
			}
			t := math.Min(math.Max(ideal, minSeriesValue), maxSeriesValue)
			for _, r := range [2]float64{seriesBelow(t, digits), seriesAbove(t, digits)} {
				e := math.Abs(1/(2*math.Pi*r*c*frequencyHz) - 1)
				better := !found || e < bestErr-pairEqual ||
					(math.Abs(e-bestErr) <= pairEqual && (c < best.C || (c == best.C && r < best.R)))
				if better {
					best, bestErr, found = RcPair{R: r, C: c}, e, true
				}
			}
		}
	}
	if !found {
		return RcPair{}, &Error{ErrEmpty, "c_min_f", "leaves no series value from c_min_f to c_max_f"}
	}
	return best, nil
}

func rangeError(arg string, x float64, rule string) error {
	if math.IsNaN(x) || math.IsInf(x, 0) {
		return &Error{ErrNotFinite, arg, rule}
	}
	return &Error{ErrNotPositive, arg, rule}
}
