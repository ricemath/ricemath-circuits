package circuits

import (
	"math"
	"testing"
)

func near(a, b float64) bool { return math.Abs(a-b) <= 1e-12*math.Max(1, math.Abs(b)) }

// Each case compares a function with a value computed from the formula in the test.
func TestValidInputs(t *testing.T) {
	const i, r, c, l, f, v, dt = 0.02, 470.0, 2.2e-6, 0.01, 1000.0, 5.0, 1e-3
	x := 2 * math.Pi * f * r * c
	cases := []struct {
		name string
		got  func() (float64, error)
		want float64
	}{
		{"OhmsLawVoltage", func() (float64, error) { return OhmsLawVoltage(i, r) }, i * r},
		{"OhmsLawCurrent", func() (float64, error) { return OhmsLawCurrent(v, r) }, v / r},
		{"OhmsLawResistance", func() (float64, error) { return OhmsLawResistance(v, i) }, v / i},
		{"PowerFromVoltage", func() (float64, error) { return PowerFromVoltage(v, r) }, v * v / r},
		{"PowerFromCurrent", func() (float64, error) { return PowerFromCurrent(i, r) }, i * i * r},
		{"Series", func() (float64, error) { return Series([]float64{r, r, r}) }, 3 * r},
		{"Parallel", func() (float64, error) { return Parallel([]float64{r, r}) }, r / 2},
		{"CapacitorsSeries", func() (float64, error) { return CapacitorsSeries([]float64{c, c}) }, c / 2},
		{"CapacitorsParallel", func() (float64, error) { return CapacitorsParallel([]float64{c, c}) }, 2 * c},
		{"VoltageDivider", func() (float64, error) { return VoltageDivider(v, r, 3*r) }, v * 0.75},
		{"CurrentDivider", func() (float64, error) { return CurrentDivider(i, r, 3*r) }, i * 0.75},
		{"ReactanceCapacitor", func() (float64, error) { return ReactanceCapacitor(f, c) }, 1 / (2 * math.Pi * f * c)},
		{"ReactanceInductor", func() (float64, error) { return ReactanceInductor(f, l) }, 2 * math.Pi * f * l},
		{"RcTimeConstant", func() (float64, error) { return RcTimeConstant(r, c) }, r * c},
		{"RlTimeConstant", func() (float64, error) { return RlTimeConstant(l, r) }, l / r},
		{"RcChargeVoltage", func() (float64, error) { return RcChargeVoltage(v, r, c, dt) }, v * (1 - math.Exp(-dt/(r*c)))},
		{"RcDischargeVoltage", func() (float64, error) { return RcDischargeVoltage(v, r, c, dt) }, v * math.Exp(-dt/(r*c))},
		{"RcCutoffHz", func() (float64, error) { return RcCutoffHz(r, c) }, 1 / (2 * math.Pi * r * c)},
		{"RlCutoffHz", func() (float64, error) { return RlCutoffHz(r, l) }, r / (2 * math.Pi * l)},
		{"RcLowpassGain", func() (float64, error) { return RcLowpassGain(f, r, c) }, 1 / math.Hypot(1, x)},
		{"RcHighpassGain", func() (float64, error) { return RcHighpassGain(f, r, c) }, x / math.Hypot(1, x)},
		{"RcLowpassPhaseRad", func() (float64, error) { return RcLowpassPhaseRad(f, r, c) }, -math.Atan(x)},
		{"RcHighpassPhaseRad", func() (float64, error) { return RcHighpassPhaseRad(f, r, c) }, math.Pi/2 - math.Atan(x)},
		{"LcResonanceHz", func() (float64, error) { return LcResonanceHz(l, c) }, 1 / (2 * math.Pi * math.Sqrt(l*c))},
		{"QualityFactorSeries", func() (float64, error) { return QualityFactorSeries(r, l, c) }, math.Sqrt(l/c) / r},
		{"BandwidthHz", func() (float64, error) { return BandwidthHz(f, 8) }, f / 8},
		{"CapacitorEnergyJ", func() (float64, error) { return CapacitorEnergyJ(c, v) }, c * v * v / 2},
		{"InductorEnergyJ", func() (float64, error) { return InductorEnergyJ(l, i) }, l * i * i / 2},
	}
	for _, tc := range cases {
		got, err := tc.got()
		if err != nil || !near(got, tc.want) {
			t.Errorf("%s = %v, %v; want %v, nil", tc.name, got, err, tc.want)
		}
	}
}

func TestRelations(t *testing.T) {
	cut, _ := RcCutoffHz(1e3, 1e-7)
	g, _ := RcLowpassGain(cut, 1e3, 1e-7)
	if !near(g, 1/math.Sqrt2) {
		t.Errorf("gain at cutoff = %v", g)
	}
	res, _ := LcResonanceHz(1e-3, 1e-6)
	xl, _ := ReactanceInductor(res, 1e-3)
	xc, _ := ReactanceCapacitor(res, 1e-6)
	if !near(xl, xc) {
		t.Errorf("reactances at resonance differ: %v %v", xl, xc)
	}
	if z, err := VoltageDivider(1, 0, 5); err != nil || z != 1 {
		t.Errorf("divider with 0 top = %v, %v", z, err)
	}
}
