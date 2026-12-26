package circuits

import (
	"bufio"
	"errors"
	"math"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
)

func floats(t *testing.T, s string) []float64 {
	var out []float64
	for _, w := range strings.Fields(s) {
		x, err := strconv.ParseFloat(w, 64)
		if err != nil {
			t.Fatal(err)
		}
		out = append(out, x)
	}
	return out
}

func close9(a, b float64) bool { return math.Abs(a-b) <= 1e-9*math.Max(1, math.Abs(b)) }

func rows(t *testing.T, file, kind string) [][]string {
	f, err := os.Open(filepath.Join("..", "tests", "data", file))
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = f.Close() }()
	var out [][]string
	sc := bufio.NewScanner(f)
	sc.Buffer(make([]byte, 1<<20), 1<<20)
	for sc.Scan() {
		if p := strings.Split(sc.Text(), "\t"); p[0] == kind {
			out = append(out, p[1:])
		}
	}
	return out
}

// onePlain is a function with one output: the plain call and the _propagate form.
type onePlain struct {
	plain func(v []float64) (float64, error)
	prop  func(v, s []float64) (Propagated, error)
}

var oneTable = map[string]onePlain{
	"voltage_divider_loaded": {func(v []float64) (float64, error) { return VoltageDividerLoaded(v[0], v[1], v[2], v[3]) },
		func(v, s []float64) (Propagated, error) { return VoltageDividerLoadedPropagate(v, s, nil) }},
	"wheatstone_voltage": {func(v []float64) (float64, error) { return WheatstoneVoltage(v[0], v[1], v[2], v[3], v[4]) },
		func(v, s []float64) (Propagated, error) { return WheatstoneVoltagePropagate(v, s, nil) }},
	"wheatstone_unknown": {func(v []float64) (float64, error) { return WheatstoneUnknown(v[0], v[1], v[2]) },
		func(v, s []float64) (Propagated, error) { return WheatstoneUnknownPropagate(v, s, nil) }},
	"rc_time_to_voltage": {func(v []float64) (float64, error) { return RcTimeToVoltage(v[0], v[1], v[2], v[3]) },
		func(v, s []float64) (Propagated, error) { return RcTimeToVoltagePropagate(v, s, nil) }},
	"quality_factor_parallel": {func(v []float64) (float64, error) { return QualityFactorParallel(v[0], v[1], v[2]) },
		func(v, s []float64) (Propagated, error) { return QualityFactorParallelPropagate(v, s, nil) }},
}

// multiTable holds the functions with several outputs.
var multiTable = map[string]func(v, s []float64) (PropagatedSet, error){
	"delta_to_wye":           func(v, s []float64) (PropagatedSet, error) { return DeltaToWyePropagate(v, s, nil) },
	"wye_to_delta":           func(v, s []float64) (PropagatedSet, error) { return WyeToDeltaPropagate(v, s, nil) },
	"impedance_rlc_series":   func(v, s []float64) (PropagatedSet, error) { return ImpedanceRlcSeriesPropagate(v, s, nil) },
	"impedance_rlc_parallel": func(v, s []float64) (PropagatedSet, error) { return ImpedanceRlcParallelPropagate(v, s, nil) },
}

func replayRows(t *testing.T) [][]string {
	return append(rows(t, "networks.tsv", "fn"), rows(t, "reactance.tsv", "fn")...)
}

// Each fn line of tests/data/*.tsv gives the value and the gradient of the function.
func TestReplayNetworkAndReactanceRows(t *testing.T) {
	seen := map[string]int{}
	for _, r := range replayRows(t) {
		name, in, out, grad := r[0], floats(t, r[1]), floats(t, r[2]), floats(t, r[3])
		zero := make([]float64, len(in))
		if one, ok := oneTable[name]; ok {
			seen[name]++
			got, err := one.plain(in)
			if err != nil || !close9(got, out[0]) {
				t.Fatalf("%s%v = %v, %v; want %v", name, in, got, err, out[0])
			}
			p, err := one.prop(in, zero)
			if err != nil || !close9(p.Output.Value, out[0]) || p.Output.StdDev != 0 {
				t.Fatalf("%s propagate: %v, %v", name, p, err)
			}
			for i := range grad {
				if !close9(p.Gradient[i], grad[i]) {
					t.Fatalf("%s gradient[%d] = %v, want %v", name, i, p.Gradient[i], grad[i])
				}
			}
		} else if multi, ok := multiTable[name]; ok {
			seen[name]++
			p, err := multi(in, zero)
			if err != nil {
				t.Fatal(name, err)
			}
			for k, o := range p.Outputs {
				if !close9(o.Value, out[k]) {
					t.Fatalf("%s output %d = %v, want %v", name, k, o.Value, out[k])
				}
				for i, g := range p.Jacobian[k] {
					if !close9(g, grad[k*len(in)+i]) {
						t.Fatalf("%s jacobian[%d][%d] = %v, want %v", name, k, i, g, grad[k*len(in)+i])
					}
				}
			}
		}
	}
	for _, name := range []string{"voltage_divider_loaded", "wheatstone_voltage", "wheatstone_unknown",
		"rc_time_to_voltage", "quality_factor_parallel", "delta_to_wye", "wye_to_delta",
		"impedance_rlc_series", "impedance_rlc_parallel"} {
		if seen[name] == 0 {
			t.Errorf("no replay line for %s", name)
		}
	}
}

// The plain calls of the multi-output functions give the values of the data lines.
func TestReplayPlainMultiOutput(t *testing.T) {
	for _, r := range replayRows(t) {
		in, out := floats(t, r[1]), floats(t, r[2])
		var got []float64
		var err error
		switch r[0] {
		case "delta_to_wye":
			var a [3]float64
			a, err = DeltaToWye(in[0], in[1], in[2])
			got = a[:]
		case "wye_to_delta":
			var a [3]float64
			a, err = WyeToDelta(in[0], in[1], in[2])
			got = a[:]
		case "impedance_rlc_series", "impedance_rlc_parallel":
			f := ImpedanceRlcSeries
			if r[0] == "impedance_rlc_parallel" {
				f = ImpedanceRlcParallel
			}
			var z Impedance
			z, err = f(in[0], in[1], in[2], in[3])
			got = []float64{z.Real, z.Imag, z.Magnitude, z.PhaseRad}
		default:
			continue
		}
		if err != nil {
			t.Fatal(r[0], err)
		}
		for k := range got {
			if !close9(got[k], out[k]) {
				t.Fatalf("%s output %d = %v, want %v", r[0], k, got[k], out[k])
			}
		}
	}
}

// Each exact line of tests/data/networks.tsv gives the fraction of ParallelExact.
func TestReplayParallelExact(t *testing.T) {
	for _, r := range rows(t, "networks.tsv", "exact") {
		var vals []uint64
		for _, w := range strings.Fields(r[0]) {
			x, _ := strconv.ParseUint(w, 10, 64)
			vals = append(vals, x)
		}
		n, d, err := ParallelExact(vals)
		wn, _ := strconv.ParseUint(r[1], 10, 64)
		wd, _ := strconv.ParseUint(r[2], 10, 64)
		if err != nil || n != wn || d != wd {
			t.Fatalf("ParallelExact%v = %d/%d, %v; want %d/%d", vals, n, d, err, wn, wd)
		}
	}
	for _, r := range rows(t, "networks.tsv", "exact_overflow") {
		var vals []uint64
		for _, w := range strings.Fields(r[0]) {
			x, _ := strconv.ParseUint(w, 10, 64)
			vals = append(vals, x)
		}
		if _, _, err := ParallelExact(vals); !errors.Is(err, ErrResult) {
			t.Errorf("overflow line: %v", err)
		}
	}
}

// One invalid input for each function: the error has the kind and the argument name.
func TestInvalidInputsNameKindAndArgument(t *testing.T) {
	nan := math.NaN()
	cases := []struct {
		name string
		err  error
		kind Kind
		arg  string
	}{
		{"VoltageDividerLoaded", second(VoltageDividerLoaded(5, 1, 1, 0)), ErrNotPositive, "r_load"},
		{"WheatstoneVoltage", second(WheatstoneVoltage(5, 1, 1, 1, nan)), ErrNotFinite, "r4"},
		{"WheatstoneUnknown", second(WheatstoneUnknown(0, 1, 1)), ErrNotPositive, "r1"},
		{"RcTimeToVoltage", second(RcTimeToVoltage(5, 1, 1, 5)), ErrNegative, "v_target"},
		{"QualityFactorParallel", second(QualityFactorParallel(1, -1, 1)), ErrNotPositive, "inductance_h"},
		{"DeltaToWye", err2(DeltaToWye(1, 0, 1)), ErrNotPositive, "r_bc"},
		{"WyeToDelta", err2(WyeToDelta(1, 1, nan)), ErrNotFinite, "r_c"},
		{"ImpedanceRlcSeries", err3(ImpedanceRlcSeries(0, 1, 1, 1)), ErrNotPositive, "frequency_hz"},
		{"ImpedanceRlcParallel", err3(ImpedanceRlcParallel(1, 0, 1, 1)), ErrNotPositive, "r"},
		{"ParallelExact", err4(ParallelExact([]uint64{})), ErrEmpty, "values"},
		{"Tolerance", second(tol(100, -1)), ErrNegative, "percent"},
		{"Tolerance value", second(tol(nan, 1)), ErrNotFinite, "value"},
	}
	for _, c := range cases {
		var e *Error
		if !errors.As(c.err, &e) || e.Kind != c.kind || e.Arg != c.arg {
			t.Errorf("%s: got %v, want %s %s", c.name, c.err, c.kind, c.arg)
		}
	}
}

func second(_ float64, err error) error  { return err }
func err2(_ [3]float64, err error) error { return err }
func err3(_ Impedance, err error) error  { return err }
func err4(_, _ uint64, err error) error  { return err }
func tol(v, p float64) (float64, error)  { m, err := Tolerance(v, p); return m.Value, err }

// Tolerance gives std_dev = percent / 100 |value| / sqrt(3).
func TestToleranceStdDev(t *testing.T) {
	m, err := Tolerance(1000, 5)
	if err != nil || m.Value != 1000 || math.Abs(m.StdDev-28.867513459481287) > 1e-12 {
		t.Fatalf("got %v, %v", m, err)
	}
}

// A correlated input changes the standard deviation; a bad matrix and a bad std_dev are refused.
func TestPropagateCorrelationAndRefusals(t *testing.T) {
	v, s := []float64{5, 1000, 1000, 3}, []float64{0.1, 10, 10, 0.1}
	a, err := VoltageDividerLoadedPropagate(v[:4], s, nil)
	if err != nil {
		t.Fatal(err)
	}
	r := [][]float64{{1, 0, 0, 0}, {0, 1, 0.9, 0}, {0, 0.9, 1, 0}, {0, 0, 0, 1}}
	b, err := VoltageDividerLoadedPropagate(v[:4], s, r)
	if err != nil || b.Output.StdDev == a.Output.StdDev {
		t.Errorf("correlation has no effect: %v %v", a.Output, b.Output)
	}
	r[0][1] = 0.5
	if _, err := VoltageDividerLoadedPropagate(v[:4], s, r); !errors.Is(err, ErrBadCorrelation) {
		t.Errorf("asymmetric matrix: %v", err)
	}
	s[1] = -1
	if _, err := VoltageDividerLoadedPropagate(v[:4], s, nil); !errors.Is(err, ErrBadStdDev) {
		t.Errorf("negative std_dev: %v", err)
	}
	u, err := WheatstoneUnknownU(Exact(100), Measured{200, 20}, Exact(300))
	if err != nil || u.Warning != nil || math.Abs(u.StdDev-60) > 1e-9 {
		t.Errorf("WheatstoneUnknownU: %v %v", u, err)
	}
	if w, _ := RcTimeToVoltageU(Exact(5), Exact(1), Measured{1, 0.6}, Exact(3)); w.Warning == nil || w.Warning.Input != "c" {
		t.Errorf("no near_limit warning: %v", w)
	}
}

// The _propagate forms of the older functions give the value and the gradient of the data lines.
func TestReplayOlderFunctionForms(t *testing.T) {
	forms := map[string]form{"ohms_law_voltage": ohmsLawVoltageForm, "ohms_law_current": ohmsLawCurrentForm,
		"ohms_law_resistance": ohmsLawResistanceForm, "power_from_voltage": powerFromVoltageForm,
		"power_from_current": powerFromCurrentForm, "reactance_capacitor": reactanceCapacitorForm,
		"reactance_inductor": reactanceInductorForm, "rc_time_constant": rcTimeConstantForm,
		"rl_time_constant": rlTimeConstantForm, "quality_factor_series": qualityFactorSeriesForm}
	n := 0
	for _, r := range replayRows(t) {
		f, ok := forms[r[0]]
		if !ok {
			continue
		}
		n++
		in, out, grad := floats(t, r[1]), floats(t, r[2]), floats(t, r[3])
		p, err := f.propagate(in, make([]float64, len(in)), nil)
		if err != nil || !close9(p.Output.Value, out[0]) {
			t.Fatalf("%s: %v %v", r[0], p, err)
		}
		for i := range grad {
			if !close9(p.Gradient[i], grad[i]) {
				t.Fatalf("%s gradient[%d] = %v, want %v", r[0], i, p.Gradient[i], grad[i])
			}
		}
	}
	if n < 100 {
		t.Errorf("only %d lines replayed", n)
	}
}
