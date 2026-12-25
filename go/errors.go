// Package circuits ports the ricemath-circuits Rust crate: everyday electronics formulas.
package circuits

import (
	"fmt"
	"math"
)

// Kind names the class of a rejected input. Each Kind is also a sentinel error for errors.Is.
type Kind string

// Sentinel kinds.
const (
	ErrNotFinite   Kind = "not finite"
	ErrNotPositive Kind = "not positive"
	ErrNegative    Kind = "negative"
	ErrEmpty       Kind = "empty"
	ErrResult      Kind = "result not finite"
	ErrZeroSum     Kind = "zero sum"
)

// Error returns the kind text.
func (k Kind) Error() string { return string(k) }

// Error is a rejected input: a kind, the argument name and the rule that the argument breaks.
type Error struct {
	Kind Kind
	Arg  string
	Rule string
}

// Error formats the error as "`arg` rule", as the Rust crate does.
func (e *Error) Error() string { return fmt.Sprintf("`%s` %s", e.Arg, e.Rule) }

// Is reports whether target is the Kind of e.
func (e *Error) Is(target error) bool {
	k, ok := target.(Kind)
	return ok && k == e.Kind
}

// Unwrap gives the kind sentinel.
func (e *Error) Unwrap() error { return e.Kind }

// limit is a lower bound; open means the bound itself is refused.
type limit struct {
	lo   float64
	open bool
}

var (
	free        = limit{math.Inf(-1), false}
	positive    = limit{0, true}
	notNegative = limit{0, false}
)

// check refuses a value that is not finite or breaks its limit.
func check(arg string, x float64, l limit) error {
	switch {
	case math.IsNaN(x) || math.IsInf(x, 0):
		return &Error{ErrNotFinite, arg, "must be finite"}
	case l.open && x <= l.lo:
		return &Error{ErrNotPositive, arg, "must be above 0"}
	case x < l.lo:
		return &Error{ErrNegative, arg, "must not be negative"}
	}
	return nil
}

// checkAll checks each value in order and returns the first error.
func checkAll(names []string, vals []float64, lims []limit) error {
	for i, x := range vals {
		if err := check(names[i], x, lims[i]); err != nil {
			return err
		}
	}
	return nil
}

// result refuses a computed value that is not finite.
func result(x float64) (float64, error) {
	if math.IsNaN(x) || math.IsInf(x, 0) {
		return 0, &Error{ErrResult, "result", "is not finite for these inputs"}
	}
	return x, nil
}

// calc checks the inputs, then returns f of them as a finite result.
func calc(names []string, lims []limit, f func(v []float64) float64, vals ...float64) (float64, error) {
	if err := checkAll(names, vals, lims); err != nil {
		return 0, err
	}
	return result(f(vals))
}

