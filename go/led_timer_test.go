package circuits

import (
	"errors"
	"math"
	"strconv"
	"testing"
)

func p1(f func(float64) (float64, error), p func(v, s, c []float64) (Propagated, error)) onePlain {
	return onePlain{func(v []float64) (float64, error) { return f(v[0]) },
		func(v, s []float64) (Propagated, error) { return p(v, s, nil) }}
}

func p2(f func(a, b float64) (float64, error), p func(v, s []float64, c [][]float64) (Propagated, error)) onePlain {
	return onePlain{func(v []float64) (float64, error) { return f(v[0], v[1]) },
		func(v, s []float64) (Propagated, error) { return p(v, s, nil) }}
}

func p3(f func(a, b, c float64) (float64, error), p func(v, s []float64, c [][]float64) (Propagated, error)) onePlain {
	return onePlain{func(v []float64) (float64, error) { return f(v[0], v[1], v[2]) },
		func(v, s []float64) (Propagated, error) { return p(v, s, nil) }}
}

func ledTimerTable() map[string]onePlain {
	one := func(f func(float64) (float64, error), p func(v, s []float64, c [][]float64) (Propagated, error)) onePlain {
		return p1(f, func(v, s, _ []float64) (Propagated, error) { return p(v, s, nil) })
	}
	return map[string]onePlain{
		"led_resistor":            p3(LedResistor, LedResistorPropagate),
		"led_resistor_power_w":    p3(LedResistorPowerW, LedResistorPowerWPropagate),
		"timer_555_monostable":    p2(Timer555Monostable, Timer555MonostablePropagate),
		"opamp_gain_inverting":    p2(OpampGainInverting, OpampGainInvertingPropagate),
		"opamp_gain_noninverting": p2(OpampGainNoninverting, OpampGainNoninvertingPropagate),
		"opamp_output_difference": p3(OpampOutputDifference, OpampOutputDifferencePropagate),
		"opamp_bandwidth_hz":      p2(OpampBandwidthHz, OpampBandwidthHzPropagate),
		"db_from_power_ratio":     one(DbFromPowerRatio, DbFromPowerRatioPropagate),
		"db_from_amplitude_ratio": one(DbFromAmplitudeRatio, DbFromAmplitudeRatioPropagate),
		"power_ratio_from_db":     one(PowerRatioFromDb, PowerRatioFromDbPropagate),
		"amplitude_ratio_from_db": one(AmplitudeRatioFromDb, AmplitudeRatioFromDbPropagate),
		"dbm_from_watt":           one(DbmFromWatt, DbmFromWattPropagate),
		"watt_from_dbm":           one(WattFromDbm, WattFromDbmPropagate),
		"battery_life_h":          p2(BatteryLifeH, BatteryLifeHPropagate),
		"wire_resistance":         p3(WireResistance, WireResistancePropagate),
		"awg_from_diameter_mm":    one(AwgFromDiameterMm, AwgFromDiameterMmPropagate),
	}
}

func checkOne(t *testing.T, name string, one onePlain, in, out, grad []float64) {
	t.Helper()
	got, err := one.plain(in)
	if err != nil || !close9(got, out[0]) {
		t.Fatalf("%s%v = %v, %v; want %v", name, in, got, err, out[0])
	}
	p, err := one.prop(in, make([]float64, len(in)))
	if err != nil || !close9(p.Output.Value, out[0]) || p.Output.StdDev != 0 {
		t.Fatalf("%s propagate: %v, %v", name, p, err)
	}
	for i := range grad {
		if !close9(p.Gradient[i], grad[i]) {
			t.Fatalf("%s gradient[%d] = %v, want %v", name, i, p.Gradient[i], grad[i])
		}
	}
}

// Each fn line of tests/data/led_timer.tsv gives the value and the gradient of the function.
func TestReplayLedTimerRows(t *testing.T) {
	table, seen := ledTimerTable(), map[string]int{}
	for _, r := range rows(t, "led_timer.tsv", "fn") {
		name, in, out, grad := r[0], floats(t, r[1]), floats(t, r[2]), floats(t, r[3])
		if one, ok := table[name]; ok {
			seen[name]++
			checkOne(t, name, one, in, out, grad)
		} else if name == "timer_555_astable" {
			seen[name]++
			a, err := Timer555Astable(in[0], in[1], in[2])
			want := toAstable(out)
			if err != nil || a.PeriodS != want.PeriodS && !close9(a.PeriodS, want.PeriodS) || !close9(a.Duty, want.Duty) ||
				!close9(a.TimeHighS, want.TimeHighS) || !close9(a.TimeLowS, want.TimeLowS) || !close9(a.FrequencyHz, want.FrequencyHz) {
				t.Fatalf("astable %v = %v, %v; want %v", in, a, err, want)
			}
			p, err := Timer555AstablePropagate(in, make([]float64, 3), nil)
			if err != nil {
				t.Fatal(err)
			}
			for k, o := range p.Outputs {
				if !close9(o.Value, out[k]) {
					t.Fatalf("astable output %d = %v, want %v", k, o.Value, out[k])
				}
				for i, g := range p.Jacobian[k] {
					if !close9(g, grad[k*3+i]) {
						t.Fatalf("astable jacobian[%d][%d] = %v, want %v", k, i, g, grad[k*3+i])
					}
				}
			}
		}
	}
	for name := range table {
		if name == "wire_resistance" || name == "awg_from_diameter_mm" {
			continue
		}
		if seen[name] == 0 {
			t.Errorf("no replay line for %s", name)
		}
	}
	if seen["timer_555_astable"] == 0 {
		t.Error("no replay line for timer_555_astable")
	}
}

// Each adc line gives the code and the voltage of the converter and the gradient for v_ref.
func TestReplayAdcRows(t *testing.T) {
	n := 0
	for _, r := range rows(t, "led_timer.tsv", "adc") {
		n++
		vIn, vRef, bits := floats(t, r[0])[0], floats(t, r[1])[0], uint32(floats(t, r[2])[0])
		code, volt, grad := uint32(floats(t, r[3])[0]), floats(t, r[4])[0], floats(t, r[5])[0]
		got, err := AdcCode(vIn, vRef, bits)
		if err != nil || got != code {
			t.Fatalf("AdcCode(%v, %v, %d) = %d, %v; want %d", vIn, vRef, bits, got, err, code)
		}
		v, err := AdcVoltage(code, vRef, bits)
		if err != nil || !close9(v, volt) {
			t.Fatalf("AdcVoltage = %v, %v; want %v", v, err, volt)
		}
		p, err := AdcVoltagePropagate(code, bits, []float64{vRef}, []float64{0}, nil)
		if err != nil || !close9(p.Gradient[0], grad) {
			t.Fatalf("AdcVoltagePropagate gradient = %v, %v; want %v", p.Gradient, err, grad)
		}
		u, err := AdcVoltageU(code, Exact(vRef), bits)
		if err != nil || u.Value != v || u.StdDev != 0 {
			t.Fatalf("AdcVoltageU = %v, %v", u, err)
		}
	}
	if n == 0 {
		t.Error("no adc lines")
	}
}

// Each parts line gives the resistors of Timer555Parts.
func TestReplayTimerPartsRows(t *testing.T) {
	n := 0
	for _, r := range rows(t, "led_timer.tsv", "parts") {
		n++
		f, d, c := floats(t, r[1])[0], floats(t, r[2])[0], floats(t, r[3])[0]
		ra, rb, err := Timer555Parts(f, d, r[0], c)
		if err != nil || ra != floats(t, r[4])[0] || rb != floats(t, r[5])[0] {
			t.Fatalf("Timer555Parts(%v, %v, %s, %v) = %v, %v, %v; want %s %s", f, d, r[0], c, ra, rb, err, r[4], r[5])
		}
	}
	if n == 0 {
		t.Error("no parts lines")
	}
}

// Each awg, awgfrom and res line of tests/data/color_wire.tsv gives the wire functions.
func TestReplayWireRows(t *testing.T) {
	table := ledTimerTable()
	for _, r := range rows(t, "color_wire.tsv", "awg") {
		n, _ := strconv.Atoi(r[0])
		d, err := AwgDiameterMm(n)
		a, err2 := AwgAreaMm2(n)
		if err != nil || err2 != nil || !close9(d, floats(t, r[1])[0]) || !close9(a, floats(t, r[2])[0]) {
			t.Fatalf("awg %d = %v %v, %v %v; want %s %s", n, d, a, err, err2, r[1], r[2])
		}
	}
	m := 0
	for _, r := range rows(t, "color_wire.tsv", "awgfrom") {
		m++
		in := floats(t, r[0])
		checkOne(t, "awg_from_diameter_mm", table["awg_from_diameter_mm"], in, floats(t, r[1]), floats(t, r[2]))
	}
	for _, r := range rows(t, "color_wire.tsv", "res") {
		m++
		in := floats(t, r[0]+" "+r[1]+" "+r[2])
		checkOne(t, "wire_resistance", table["wire_resistance"], in, floats(t, r[3]), floats(t, r[4]+" "+r[5]+" "+r[6]))
	}
	if m == 0 {
		t.Error("no wire lines")
	}
}

// The U forms with exact inputs equal the plain calls.
func TestLedTimerUFormsEqualPlain(t *testing.T) {
	u, err := LedResistorU(Exact(5), Exact(2), Exact(0.02))
	if err != nil || !close9(u.Value, 150) || u.StdDev != 0 {
		t.Fatalf("LedResistorU = %v, %v", u, err)
	}
	us, err := Timer555AstableU(Exact(1e3), Exact(1e3), Exact(1e-6))
	if err != nil || len(us) != 5 || !close9(us[4].Value, 2.0/3) {
		t.Fatalf("Timer555AstableU = %v, %v", us, err)
	}
	w, err := WireResistanceU(Exact(10), Exact(1e-6), Exact(1.7e-8))
	if err != nil || !close9(w.Value, 0.17) {
		t.Fatalf("WireResistanceU = %v, %v", w, err)
	}
	a, err := AwgFromDiameterMmU(Exact(1))
	if err != nil || a.StdDev != 0 {
		t.Fatalf("AwgFromDiameterMmU = %v, %v", a, err)
	}
}

// One invalid input for each function: the error has the kind and the argument name.
func TestLedTimerInvalidInputsNameKindAndArgument(t *testing.T) {
	nan, ins := math.NaN(), math.Inf(1)
	_, _, partsErr := Timer555Parts(1e3, 0.5, "E12", 1e-7)
	_, _, partsSeries := Timer555Parts(1e3, 0.6, "E5", 1e-7)
	_, astErr := Timer555Astable(1, 0, 1)
	_, adcErr := AdcCode(6, 5, 8)
	_, adcBits := AdcCode(1, 5, 25)
	_, adcVErr := AdcVoltage(256, 5, 8)
	_, dErr := AwgDiameterMm(61)
	_, aErr := AwgAreaMm2(-4)
	_, gErr := AwgFromDiameterMm(nan)
	cases := []struct {
		name string
		err  error
		kind Kind
		arg  string
	}{
		{"LedResistor", second(LedResistor(2, 3, 0.02)), ErrNotPositive, "v_supply"},
		{"LedResistorPowerW", second(LedResistorPowerW(5, 2, 0)), ErrNotPositive, "current_a"},
		{"Timer555Astable", astErr, ErrNotPositive, "rb"},
		{"Timer555Monostable", second(Timer555Monostable(1, nan)), ErrNotFinite, "c"},
		{"Timer555Parts", partsErr, ErrNotPositive, "duty"},
		{"Timer555PartsSeries", partsSeries, ErrEmpty, "series"},
		{"OpampGainInverting", second(OpampGainInverting(1, 0)), ErrNotPositive, "r_in"},
		{"OpampGainNoninverting", second(OpampGainNoninverting(-1, 1)), ErrNegative, "r_f"},
		{"OpampOutputDifference", second(OpampOutputDifference(1, ins, 0)), ErrNotFinite, "v_plus"},
		{"OpampBandwidthHz", second(OpampBandwidthHz(1, 0)), ErrNotPositive, "noise_gain"},
		{"DbFromPowerRatio", second(DbFromPowerRatio(0)), ErrNotPositive, "ratio"},
		{"DbFromAmplitudeRatio", second(DbFromAmplitudeRatio(-1)), ErrNotPositive, "ratio"},
		{"PowerRatioFromDb", second(PowerRatioFromDb(nan)), ErrNotFinite, "db"},
		{"AmplitudeRatioFromDb", second(AmplitudeRatioFromDb(ins)), ErrNotFinite, "db"},
		{"DbmFromWatt", second(DbmFromWatt(0)), ErrNotPositive, "watt"},
		{"WattFromDbm", second(WattFromDbm(nan)), ErrNotFinite, "dbm"},
		{"AdcCode", adcErr, ErrNegative, "v_in"},
		{"AdcCodeBits", adcBits, ErrNotPositive, "bits"},
		{"AdcVoltage", adcVErr, ErrResult, "code"},
		{"BatteryLifeH", second(BatteryLifeH(1, 0)), ErrNotPositive, "current_a"},
		{"AwgDiameterMm", dErr, ErrNotPositive, "gauge"},
		{"AwgAreaMm2", aErr, ErrNotPositive, "gauge"},
		{"AwgFromDiameterMm", gErr, ErrNotFinite, "diameter_mm"},
		{"WireResistance", second(WireResistance(1, 0, 1)), ErrNotPositive, "area_m2"},
	}
	for _, c := range cases {
		var e *Error
		if !errors.As(c.err, &e) || e.Kind != c.kind || e.Arg != c.arg {
			t.Errorf("%s: got %v, want kind %q arg %q", c.name, c.err, c.kind, c.arg)
		}
	}
}
