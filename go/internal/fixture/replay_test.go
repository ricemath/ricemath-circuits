package fixture

import (
	"math"
	"path/filepath"
	"testing"

	c "github.com/ricemath/ricemath-circuits/go"
)

// valueTol is the relative tolerance of the Rust tests for a value (tests/networks.rs).
const valueTol = 1e-13

type fn = func(v []float64) (float64, error)

// scalar maps a fixture name to the Go function; a name that is absent has no Go function yet.
var scalar = map[string]fn{
	"ohms_law_voltage":      func(v []float64) (float64, error) { return c.OhmsLawVoltage(v[0], v[1]) },
	"ohms_law_current":      func(v []float64) (float64, error) { return c.OhmsLawCurrent(v[0], v[1]) },
	"ohms_law_resistance":   func(v []float64) (float64, error) { return c.OhmsLawResistance(v[0], v[1]) },
	"power_from_voltage":    func(v []float64) (float64, error) { return c.PowerFromVoltage(v[0], v[1]) },
	"power_from_current":    func(v []float64) (float64, error) { return c.PowerFromCurrent(v[0], v[1]) },
	"voltage_divider":       func(v []float64) (float64, error) { return c.VoltageDivider(v[0], v[1], v[2]) },
	"current_divider":       func(v []float64) (float64, error) { return c.CurrentDivider(v[0], v[1], v[2]) },
	"series":                func(v []float64) (float64, error) { return c.Series(v) },
	"parallel":              func(v []float64) (float64, error) { return c.Parallel(v) },
	"capacitors_series":     func(v []float64) (float64, error) { return c.CapacitorsSeries(v) },
	"capacitors_parallel":   func(v []float64) (float64, error) { return c.CapacitorsParallel(v) },
	"reactance_capacitor":   func(v []float64) (float64, error) { return c.ReactanceCapacitor(v[0], v[1]) },
	"reactance_inductor":    func(v []float64) (float64, error) { return c.ReactanceInductor(v[0], v[1]) },
	"rc_time_constant":      func(v []float64) (float64, error) { return c.RcTimeConstant(v[0], v[1]) },
	"rl_time_constant":      func(v []float64) (float64, error) { return c.RlTimeConstant(v[0], v[1]) },
	"rc_charge_voltage":     func(v []float64) (float64, error) { return c.RcChargeVoltage(v[0], v[1], v[2], v[3]) },
	"rc_discharge_voltage":  func(v []float64) (float64, error) { return c.RcDischargeVoltage(v[0], v[1], v[2], v[3]) },
	"rc_cutoff_hz":          func(v []float64) (float64, error) { return c.RcCutoffHz(v[0], v[1]) },
	"rl_cutoff_hz":          func(v []float64) (float64, error) { return c.RlCutoffHz(v[0], v[1]) },
	"rc_lowpass_gain":       func(v []float64) (float64, error) { return c.RcLowpassGain(v[0], v[1], v[2]) },
	"rc_highpass_gain":      func(v []float64) (float64, error) { return c.RcHighpassGain(v[0], v[1], v[2]) },
	"rc_lowpass_phase_rad":  func(v []float64) (float64, error) { return c.RcLowpassPhaseRad(v[0], v[1], v[2]) },
	"rc_highpass_phase_rad": func(v []float64) (float64, error) { return c.RcHighpassPhaseRad(v[0], v[1], v[2]) },
	"lc_resonance_hz":       func(v []float64) (float64, error) { return c.LcResonanceHz(v[0], v[1]) },
	"quality_factor_series": func(v []float64) (float64, error) { return c.QualityFactorSeries(v[0], v[1], v[2]) },
	"bandwidth_hz":          func(v []float64) (float64, error) { return c.BandwidthHz(v[0], v[1]) },
	"capacitor_energy_j":    func(v []float64) (float64, error) { return c.CapacitorEnergyJ(v[0], v[1]) },
	"inductor_energy_j":     func(v []float64) (float64, error) { return c.InductorEnergyJ(v[0], v[1]) },
}

// Each fixture row of a function that the Go package has agrees with the Rust value.
func TestReplayAgreesWithRust(t *testing.T) {
	seen := map[string]int{}
	for _, file := range []string{"networks.tsv", "reactance.tsv"} {
		rows, err := Read(filepath.Join("..", "..", "..", "tests", "data", file))
		if err != nil {
			t.Fatal(err)
		}
		for _, r := range rows {
			if r.Kind != "fn" && r.Kind != "slice" {
				continue
			}
			f, ok := scalar[r.Fields[0]]
			if !ok {
				continue
			}
			in, _ := Floats(r.Fields[1])
			out, _ := Floats(r.Fields[2])
			if len(out) != 1 {
				t.Fatalf("%s line %d: %d outputs", file, r.Line, len(out))
			}
			got, err := f(in)
			if err != nil {
				t.Errorf("%s line %d %s: %v", file, r.Line, r.Fields[0], err)
				continue
			}
			if math.Abs(got-out[0]) > valueTol*math.Max(math.Abs(out[0]), math.SmallestNonzeroFloat64) {
				t.Errorf("%s line %d %s: got %v, Rust %v", file, r.Line, r.Fields[0], got, out[0])
			}
			seen[r.Fields[0]]++
		}
	}
	for name := range scalar {
		if seen[name] == 0 {
			t.Errorf("no fixture row replayed for %s", name)
		}
	}
}
