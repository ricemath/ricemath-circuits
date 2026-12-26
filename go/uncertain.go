package circuits

import (
	"fmt"
	"math"
)

// Kinds of the _u and _propagate forms.
const (
	ErrBadStdDev      Kind = "bad std_dev"
	ErrBadCorrelation Kind = "bad correlation"
)

// Measured is a value with a standard deviation (spec/uncertainty.md section 1).
type Measured struct{ Value, StdDev float64 }

// NewMeasured makes a Measured; the standard deviation must be finite and not negative.
func NewMeasured(value, stdDev float64) (Measured, error) {
	if math.IsNaN(stdDev) || math.IsInf(stdDev, 0) || stdDev < 0 {
		return Measured{}, &Error{ErrBadStdDev, "", "std_dev is negative, infinite or NaN"}
	}
	return Measured{value, stdDev}, nil
}

// Exact makes a Measured with standard deviation 0.
func Exact(value float64) Measured { return Measured{value, 0} }

// Warning names an input whose nominal value is within 2 standard deviations of its limit.
type Warning struct{ Kind, Input string }

// String formats the warning as "near_limit: input".
func (w Warning) String() string { return w.Kind + ": " + w.Input }

// Uncertain is a result with its standard deviation and an optional warning.
type Uncertain struct {
	Value, StdDev float64
	Warning       *Warning
}

// String formats "value +/- std_dev" and the warning when there is one.
func (u Uncertain) String() string {
	s := fmt.Sprintf("%v +/- %v", u.Value, u.StdDev)
	if u.Warning != nil {
		s += " (warning: " + u.Warning.String() + ")"
	}
	return s
}

// Propagated is the result of a _propagate form with one output: the result and the gradient.
type Propagated struct {
	Output   Uncertain
	Gradient []float64
}

// PropagatedSet is the result of a _propagate form with several outputs.
type PropagatedSet struct {
	Outputs  []Uncertain
	Jacobian [][]float64
}

// Tolerance gives a part with a tolerance as a Measured: std_dev = percent / 100 |value| / sqrt(3)
// (uniform distribution, JCGM 100:2008 clause 4.3.7).
func Tolerance(value, percent float64) (Measured, error) {
	if math.IsNaN(value) || math.IsInf(value, 0) {
		return Measured{}, &Error{ErrNotFinite, "value", "must be finite"}
	}
	if math.IsNaN(percent) || math.IsInf(percent, 0) || percent < 0 {
		return Measured{}, &Error{ErrNegative, "percent", "must be finite and not negative"}
	}
	sd := percent / 100 * math.Abs(value) / math.Sqrt(3)
	if math.IsInf(sd, 0) {
		return Measured{}, &Error{ErrResult, "value", "gives a standard deviation that is not finite"}
	}
	return Measured{value, sd}, nil
}

// checkProp checks the standard deviations and the correlation matrix.
func checkProp(names []string, sds []float64, corr [][]float64) error {
	if len(sds) != len(names) {
		return &Error{ErrBadStdDev, "std_devs", "must have one entry for each input"}
	}
	for i, s := range sds {
		if math.IsNaN(s) || math.IsInf(s, 0) || s < 0 {
			return &Error{ErrBadStdDev, names[i], "std_dev is negative, infinite or NaN"}
		}
	}
	if corr == nil {
		return nil
	}
	bad := func(why string) error { return &Error{ErrBadCorrelation, "correlation", "matrix " + why} }
	if len(corr) != len(names) {
		return bad("has the wrong size")
	}
	for i := range corr {
		if len(corr[i]) != len(names) {
			return bad("has the wrong size")
		}
		if corr[i][i] != 1 {
			return bad("has a diagonal other than 1")
		}
		for j := 0; j < i; j++ {
			if corr[i][j] != corr[j][i] {
				return bad("is not symmetric")
			}
			if !(corr[i][j] >= -1 && corr[i][j] <= 1) {
				return bad("has an entry outside -1 to 1")
			}
		}
	}
	return nil
}

// stdDev is sqrt(sum g_i g_j u_i u_j r_ij); r is the identity when corr is nil.
func stdDev(g, sds []float64, corr [][]float64) (float64, error) {
	variance := 0.0
	for i := range g {
		for j := range g {
			r := 0.0
			switch {
			case corr != nil:
				r = corr[i][j]
			case i == j:
				r = 1
			}
			variance += g[i] * g[j] * sds[i] * sds[j] * r
		}
	}
	sd := math.Sqrt(math.Max(variance, 0))
	if math.IsNaN(sd) || math.IsInf(sd, 0) {
		return 0, &Error{ErrResult, "std_dev", "gives a result standard deviation that is not finite"}
	}
	return sd, nil
}

// nearLimit finds the first input within 2 standard deviations of its lower limit.
func nearLimit(names []string, ls []limit, vals, sds []float64) *Warning {
	for i := range vals {
		low := vals[i] - 2*sds[i]
		if sds[i] > 0 && (ls[i].open && low <= ls[i].lo || !ls[i].open && low < ls[i].lo) {
			return &Warning{"near_limit", names[i]}
		}
	}
	return nil
}

func allFinite(g []float64) error {
	for _, x := range g {
		if math.IsNaN(x) || math.IsInf(x, 0) {
			return &Error{ErrResult, "result", "has a derivative that is not finite"}
		}
	}
	return nil
}

// form is one function with one output: its names, limits, core and exact gradient.
type form struct {
	names []string
	lims  []limit
	core  func(v []float64) (float64, error)
	grad  func(v []float64) []float64
}

func (f form) propagate(vals, sds []float64, corr [][]float64) (Propagated, error) {
	if err := checkProp(f.names, sds, corr); err != nil {
		return Propagated{}, err
	}
	if len(vals) != len(f.names) {
		return Propagated{}, &Error{ErrEmpty, "values", "must have one entry for each input"}
	}
	if err := checkAll(f.names, vals, f.lims); err != nil {
		return Propagated{}, err
	}
	value, err := f.core(vals)
	if err != nil {
		return Propagated{}, err
	}
	g := f.grad(vals)
	if err := allFinite(g); err != nil {
		return Propagated{}, err
	}
	sd, err := stdDev(g, sds, corr)
	if err != nil {
		return Propagated{}, err
	}
	return Propagated{Uncertain{value, sd, nearLimit(f.names, f.lims, vals, sds)}, g}, nil
}

func (f form) u(m ...Measured) (Uncertain, error) {
	vals, sds := make([]float64, len(m)), make([]float64, len(m))
	for i, x := range m {
		vals[i], sds[i] = x.Value, x.StdDev
	}
	p, err := f.propagate(vals, sds, nil)
	return p.Output, err
}

// formSet is one function with several outputs and its Jacobian (a row for each output).
type formSet struct {
	names []string
	lims  []limit
	core  func(v []float64) ([]float64, error)
	jac   func(v []float64) [][]float64
}

func (f formSet) propagate(vals, sds []float64, corr [][]float64) (PropagatedSet, error) {
	if err := checkProp(f.names, sds, corr); err != nil {
		return PropagatedSet{}, err
	}
	if len(vals) != len(f.names) {
		return PropagatedSet{}, &Error{ErrEmpty, "values", "must have one entry for each input"}
	}
	if err := checkAll(f.names, vals, f.lims); err != nil {
		return PropagatedSet{}, err
	}
	out, err := f.core(vals)
	if err != nil {
		return PropagatedSet{}, err
	}
	jac := f.jac(vals)
	w := nearLimit(f.names, f.lims, vals, sds)
	res := make([]Uncertain, len(out))
	for k := range out {
		if err := allFinite(jac[k]); err != nil {
			return PropagatedSet{}, err
		}
		sd, err := stdDev(jac[k], sds, corr)
		if err != nil {
			return PropagatedSet{}, err
		}
		res[k] = Uncertain{out[k], sd, w}
	}
	return PropagatedSet{res, jac}, nil
}

func (f formSet) u(m ...Measured) ([]Uncertain, error) {
	vals, sds := make([]float64, len(m)), make([]float64, len(m))
	for i, x := range m {
		vals[i], sds[i] = x.Value, x.StdDev
	}
	p, err := f.propagate(vals, sds, nil)
	return p.Outputs, err
}

// resultOK is result without the value: it refuses a value that is not finite.
func resultOK(x float64) (float64, error) { return result(x) }
