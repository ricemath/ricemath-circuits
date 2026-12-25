package circuits

import (
	"math"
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
