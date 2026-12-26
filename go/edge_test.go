package circuits

import (
	"errors"
	"math"
	"strings"
	"testing"
)

var (
	nan = math.NaN()
	inf = math.Inf(1)
)

// Every function is called with each edge value in each argument slot: no panic, and a
// returned value is finite when the error is nil.
func TestEdgeInputs(t *testing.T) {
	edges := []float64{0, -1, nan, inf, negInf(), math.SmallestNonzeroFloat64, math.MaxFloat64, 1}
	f2 := []func(a, b float64) (float64, error){
		OhmsLawVoltage, OhmsLawCurrent, OhmsLawResistance, PowerFromVoltage, PowerFromCurrent,
		ReactanceCapacitor, ReactanceInductor, RcTimeConstant, RlTimeConstant, RcCutoffHz, RlCutoffHz,
		LcResonanceHz, BandwidthHz, CapacitorEnergyJ, InductorEnergyJ,
	}
	f3 := []func(a, b, c float64) (float64, error){
		VoltageDivider, CurrentDivider, RcLowpassGain, RcHighpassGain, RcLowpassPhaseRad,
		RcHighpassPhaseRad, QualityFactorSeries,
	}
	f4 := []func(a, b, c, d float64) (float64, error){RcChargeVoltage, RcDischargeVoltage}
	ok := func(x float64, err error) {
		if err == nil && (math.IsNaN(x) || math.IsInf(x, 0)) {
			t.Fatalf("nil error with value %v", x)
		}
	}
	for _, a := range edges {
		for _, b := range edges {
			for _, f := range f2 {
				ok(f(a, b))
			}
			for _, c := range edges {
				for _, f := range f3 {
					ok(f(a, b, c))
				}
				for _, d := range edges {
					for _, f := range f4 {
						ok(f(a, b, c, d))
					}
				}
			}
		}
	}
	for _, s := range [][]float64{nil, {}, {nan}, {inf}, {0}, {-1}, {1, 0}, {math.MaxFloat64, math.MaxFloat64}} {
		ok(Series(s))
		ok(Parallel(s))
		ok(CapacitorsSeries(s))
		ok(CapacitorsParallel(s))
	}
}

func negInf() float64 { return -inf }

// The pair rows of tests/data/reactance.tsv are replayed in place.
func TestRcPairForCutoffReplay(t *testing.T) {
	rs := rows(t, "reactance.tsv", "pair")
	if len(rs) == 0 {
		t.Fatal("no pair rows")
	}
	for _, f := range rs {
		v := floats(t, strings.Join([]string{f[1], f[2], f[3], f[4], f[5]}, " "))
		got, err := RcPairForCutoff(v[0], f[0], v[1], v[2])
		if err != nil {
			t.Fatalf("%v: %v", f, err)
		}
		if got.R != v[3] || got.C != v[4] {
			t.Errorf("%v: got %v", f, got)
		}
	}
}

func TestRcPairForCutoffRejects(t *testing.T) {
	cases := []struct {
		name string
		call func() (RcPair, error)
		kind Kind
		arg  string
	}{
		{"frequency", func() (RcPair, error) { return RcPairForCutoff(0, "E12", 1e-7, 1e-6) }, ErrNotPositive, "frequency_hz"},
		{"nan", func() (RcPair, error) { return RcPairForCutoff(nan, "E12", 1e-7, 1e-6) }, ErrNotFinite, "frequency_hz"},
		{"c_min", func() (RcPair, error) { return RcPairForCutoff(1, "E12", -1, 1) }, ErrNotPositive, "c_min_f"},
		{"c_max", func() (RcPair, error) { return RcPairForCutoff(1, "E12", 1e-6, 1e-7) }, ErrNotPositive, "c_max_f"},
		{"series", func() (RcPair, error) { return RcPairForCutoff(1, "E5", 1e-7, 1e-6) }, ErrEmpty, "series"},
		{"no value", func() (RcPair, error) { return RcPairForCutoff(1, "E3", 1.1e-7, 1.2e-7) }, ErrEmpty, "c_min_f"},
	}
	for _, c := range cases {
		_, err := c.call()
		var e *Error
		if !errors.As(err, &e) || e.Kind != c.kind || e.Arg != c.arg {
			t.Errorf("%s: got %v", c.name, err)
		}
	}
}
