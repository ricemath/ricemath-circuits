package circuits

import (
	"errors"
	"math"
	"strings"
	"testing"
)

func colorsOf(t *testing.T, s string) []Color {
	var out []Color
	for _, n := range strings.Split(s, ",") {
		found := false
		for i, c := range ColorTable {
			if c.Name == n {
				out, found = append(out, Color(i)), true
			}
		}
		if !found {
			t.Fatalf("unknown colour %q", n)
		}
	}
	return out
}

func f64(t *testing.T, s string) float64 { return floats(t, s)[0] }

// Each case line of tests/data/e_series.tsv gives the below, above and nearest values and the membership.
func TestReplayESeriesCases(t *testing.T) {
	n := 0
	for _, r := range rows(t, "e_series.tsv", "case") {
		s, v := r[0], f64(t, r[1])
		below, above, near := f64(t, r[2]), f64(t, r[3]), f64(t, r[4])
		got, err := ESeriesBelow(v, s)
		if err != nil || got != below {
			t.Fatalf("below %s %v = %v, %v; want %v", s, v, got, err, below)
		}
		if got, err = ESeriesAbove(v, s); err != nil || got != above {
			t.Fatalf("above %s %v = %v, %v; want %v", s, v, got, err, above)
		}
		if got, err = NearestESeries(v, s); err != nil || got != near {
			t.Fatalf("nearest %s %v = %v, %v; want %v", s, v, got, err, near)
		}
		if IsESeries(v, s) != (r[5] == "1") {
			t.Fatalf("is %s %v", s, v)
		}
		if !IsESeries(below, s) || !IsESeries(above, s) {
			t.Fatalf("neighbours of %v are members", v)
		}
		p, err := NearestESeriesPropagate([]float64{v}, []float64{0}, nil, s)
		if err != nil || p.Output.Value != near || p.Gradient[0] != 0 || p.Output.StdDev != 0 {
			t.Fatalf("propagate %s %v: %v, %v", s, v, p, err)
		}
		u, err := NearestESeriesU(Exact(v), s)
		if err != nil || u.Value != near {
			t.Fatalf("u %s %v: %v, %v", s, v, u, err)
		}
		n++
	}
	if n != 350 {
		t.Errorf("%d case lines", n)
	}
}

// The table lines give the digits of ESeriesValues, and the tolerance lines of SeriesTolerancePercent match the table.
func TestReplayESeriesTableAndTolerance(t *testing.T) {
	for _, r := range rows(t, "e_series.tsv", "table") {
		d, err := ESeriesValues(r[0])
		if err != nil || len(d) == 0 {
			t.Fatal(r[0], err)
		}
		i, _ := int(f64(t, r[1])), 0
		if float64(d[i]) != f64(t, r[2]) {
			t.Fatalf("%s[%d] = %d, want %s", r[0], i, d[i], r[2])
		}
	}
	for s, want := range map[string]float64{"E6": 20, "E12": 10, "E24": 5, "E48": 2, "E96": 1, "E192": 0.5} {
		if got, err := SeriesTolerancePercent(s); err != nil || got != want {
			t.Errorf("%s = %v, %v", s, got, err)
		}
	}
	if _, err := SeriesTolerancePercent("E3"); !errors.Is(err, ErrNoValue) {
		t.Errorf("E3: %v", err)
	}
}

// A value in a step gives an unavailable result; a value far from a step has standard deviation 0.
func TestESeriesStepForms(t *testing.T) {
	u, err := NearestESeriesU(Measured{4700, 10}, "E12")
	if err != nil || u.Value != 4700 || u.StdDev != 0 {
		t.Errorf("%v, %v", u, err)
	}
	if _, err = ESeriesBelowU(Measured{5120, 400}, "E12"); !errors.Is(err, ErrUnavailable) {
		t.Errorf("step: %v", err)
	}
	if _, err = ESeriesAboveU(Measured{4700, 1}, "E12"); err != nil {
		t.Error(err)
	}
	for _, f := range []func(v, s []float64, c [][]float64, x string) (Propagated, error){
		ESeriesBelowPropagate, ESeriesAbovePropagate, NearestESeriesPropagate} {
		if _, err := f([]float64{4700}, []float64{0}, [][]float64{{2}}, "E12"); !errors.Is(err, ErrBadCorrelation) {
			t.Errorf("correlation: %v", err)
		}
	}
}

// Each divider line of tests/data/networks.tsv gives the top and bottom resistors.
func TestReplayDividerBestPair(t *testing.T) {
	n := 0
	for _, r := range rows(t, "networks.tsv", "divider") {
		v := floats(t, strings.Join(r[1:], " "))
		top, bottom, err := DividerBestPair(v[0], r[0], v[1], v[2])
		if err != nil || top != v[3] || bottom != v[4] {
			t.Fatalf("%v: %v %v %v", r, top, bottom, err)
		}
		n++
	}
	if n == 0 {
		t.Fatal("no divider lines")
	}
}

// Each pair line of tests/data/networks.tsv gives the kind, the parts and the value.
func TestReplayResistorBestPair(t *testing.T) {
	kinds := map[string]PairKind{"single": PairSingle, "series": PairSeries, "parallel": PairParallel}
	n := 0
	for _, r := range rows(t, "networks.tsv", "pair") {
		got, err := ResistorBestPair(f64(t, r[1]), r[0])
		want := ResistorPair{kinds[r[2]], f64(t, r[3]), f64(t, r[4]), f64(t, r[5])}
		if err != nil || got.Kind != want.Kind || got.First != want.First || got.Second != want.Second ||
			!close9(got.Value, want.Value) {
			t.Fatalf("%v: %v %v", r, got, err)
		}
		n++
	}
	if n == 0 {
		t.Fatal("no pair lines")
	}
}

// Each color line gives the value, tolerance and temperature coefficient; the code of the value reads back.
func TestReplayColors(t *testing.T) {
	n := 0
	for _, r := range rows(t, "color_wire.tsv", "color") {
		bands := colorsOf(t, r[0])
		got, err := ResistorFromColors(bands)
		if err != nil || !close9(got.Value, f64(t, r[1])) || got.TolerancePercent != f64(t, r[2]) {
			t.Fatalf("%v: %v %v", r, got, err)
		}
		if (r[3] != "-") != got.HasTempCoeff || (got.HasTempCoeff && got.TempCoeffPpm != f64(t, r[3])) {
			t.Fatalf("%v tempco: %v", r, got)
		}
		if len(bands) >= 3 && len(bands) <= 5 && len(bands) != 6 {
			code, err := ResistorColorCode(got.Value, got.TolerancePercent, len(bands))
			if err == nil {
				back, err := ResistorFromColors(code)
				if err != nil || back.Value != got.Value {
					t.Fatalf("%v: code %v back %v %v", r, code, back, err)
				}
			}
		}
		n++
	}
	if n == 0 {
		t.Fatal("no color lines")
	}
}

// The code of 4700 ohm and 5 percent is yellow, violet, red, gold; the _u form gives the colours.
func TestResistorColorCodeForms(t *testing.T) {
	want := []Color{Yellow, Violet, Red, Gold}
	got, err := ResistorColorCode(4700, 5, 4)
	if err != nil || !sameColors(got, want) {
		t.Fatalf("%v, %v", got, err)
	}
	u, c, err := ResistorColorCodeU(Measured{4700, 1}, 5, 4)
	if err != nil || u.Value != 4700 || !sameColors(c, want) {
		t.Fatalf("%v %v %v", u, c, err)
	}
	if _, _, err = ResistorColorCodeU(Measured{4700, 100}, 5, 4); !errors.Is(err, ErrUnavailable) {
		t.Errorf("%v", err)
	}
	p, c, err := ResistorColorCodePropagate([]float64{4700}, []float64{0}, nil, 5, 4)
	if err != nil || p.Gradient[0] != 0 || !sameColors(c, want) {
		t.Fatalf("%v %v %v", p, c, err)
	}
	if _, _, err = ResistorColorCodePropagate([]float64{4700}, []float64{0}, [][]float64{{2}}, 5, 4); !errors.Is(err, ErrBadCorrelation) {
		t.Errorf("%v", err)
	}
}

// Each rmark and cmark line gives the value of the mark.
func TestReplayMarks(t *testing.T) {
	for _, k := range []struct {
		kind string
		f    func(string) (float64, error)
	}{{"rmark", ResistorFromMark}, {"cmark", CapacitorFromMark}} {
		rs := rows(t, "color_wire.tsv", k.kind)
		if len(rs) == 0 {
			t.Fatal("no lines", k.kind)
		}
		for _, r := range rs {
			got, err := k.f(r[0])
			if err != nil || !close9(got, f64(t, r[1])) {
				t.Fatalf("%s %v: %v, %v", k.kind, r, got, err)
			}
		}
	}
}

// One invalid input for each function gives the kind and the argument name.
func TestInvalidInputsOfSeriesPairsColorsMarks(t *testing.T) {
	nan := math.NaN()
	_, e1 := ESeriesValues("E5")
	_, e2 := ESeriesBelow(0, "E12")
	_, e3 := ESeriesAbove(nan, "E12")
	_, e4 := NearestESeries(1e16, "E12")
	_, e5 := SeriesTolerancePercent("E3")
	_, _, e6 := DividerBestPair(1.5, "E12", 1, 10)
	_, e7 := ResistorBestPair(-1, "E12")
	_, e8 := ResistorFromColors([]Color{Red})
	_, e9 := ResistorColorCode(4700, 5, 7)
	_, e10 := ResistorFromMark("4X7")
	_, e11 := CapacitorFromMark("")
	_, e12 := ESeriesBelowU(Measured{0, 1}, "E12")
	_, _, e13 := ResistorColorCodeU(Measured{4700, nan}, 5, 4)
	for i, c := range []struct {
		err  error
		kind Kind
		arg  string
	}{{e1, ErrEmpty, "series"}, {e2, ErrOutOfRange, "value"}, {e3, ErrNotFinite, "value"},
		{e4, ErrOutOfRange, "value"}, {e5, ErrNoValue, "series"}, {e6, ErrOutOfRange, "ratio"},
		{e7, ErrOutOfRange, "value"}, {e8, ErrInvalid, "bands"}, {e9, ErrInvalid, "bands"},
		{e10, ErrInvalid, "text"}, {e11, ErrInvalid, "text"}, {e12, ErrOutOfRange, "value"},
		{e13, ErrBadStdDev, "value"}} {
		var e *Error
		if !errors.As(c.err, &e) || e.Kind != c.kind || e.Arg != c.arg {
			t.Errorf("case %d: %v, want %s %s", i+1, c.err, c.kind, c.arg)
		}
	}
	if IsESeries(4800, "E12") || IsESeries(nan, "E12") || !IsESeries(4700, "E12") {
		t.Error("IsESeries")
	}
}
