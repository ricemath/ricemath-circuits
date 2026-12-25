package circuits

import (
	"errors"
	"testing"
)

type rejected struct {
	name string
	call func() (float64, error)
	kind Kind
	arg  string
}

func rejects() []rejected {
	return []rejected{
		{"nan", func() (float64, error) { return OhmsLawVoltage(nan, 1) }, ErrNotFinite, "current"},
		{"negative", func() (float64, error) { return OhmsLawVoltage(1, -1) }, ErrNegative, "resistance"},
		{"zero", func() (float64, error) { return OhmsLawCurrent(1, 0) }, ErrNotPositive, "resistance"},
		{"empty", func() (float64, error) { return Series(nil) }, ErrEmpty, "values"},
		{"parallel zero", func() (float64, error) { return Parallel([]float64{1, 0}) }, ErrNotPositive, "values"},
		{"divider zero sum", func() (float64, error) { return VoltageDivider(1, 0, 0) }, ErrZeroSum, "r_bottom"},
		{"current divider zero sum", func() (float64, error) { return CurrentDivider(1, 0, 0) }, ErrZeroSum, "r_other"},
		{"overflow", func() (float64, error) { return OhmsLawVoltage(1e300, 1e300) }, ErrResult, "result"},
		{"filter overflow", func() (float64, error) { return RcLowpassGain(1e300, 1e300, 1e300) }, ErrResult, "result"},
		{"time negative", func() (float64, error) { return RcChargeVoltage(1, 1, 1, -1) }, ErrNegative, "time_s"},
	}
}

func TestErrorFields(t *testing.T) {
	for _, tc := range rejects() {
		_, err := tc.call()
		var e *Error
		if !errors.As(err, &e) {
			t.Errorf("%s: no *Error: %v", tc.name, err)
			continue
		}
		if e.Kind == "" || e.Arg == "" || e.Rule == "" {
			t.Errorf("%s: unset field in %+v", tc.name, e)
		}
	}
}

func TestErrorsIs(t *testing.T) {
	for _, tc := range rejects() {
		_, err := tc.call()
		if !errors.Is(err, tc.kind) {
			t.Errorf("%s: errors.Is(%v, %q) false", tc.name, err, tc.kind)
		}
		if errors.Is(err, Kind("other")) {
			t.Errorf("%s: matches a wrong kind", tc.name)
		}
	}
}

func TestErrorsAs(t *testing.T) {
	for _, tc := range rejects() {
		_, err := tc.call()
		var e *Error
		if !errors.As(err, &e) || e.Kind != tc.kind || e.Arg != tc.arg {
			t.Errorf("%s: got %+v; want kind %q arg %q", tc.name, e, tc.kind, tc.arg)
		}
	}
	var e error = &Error{ErrEmpty, "values", "must not be empty"}
	if e.Error() != "`values` must not be empty" {
		t.Errorf("text = %q", e.Error())
	}
}
