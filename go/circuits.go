package circuits

import "math"

const tau = 2 * math.Pi

func lims(l ...limit) []limit { return l }
func nm(n ...string) []string { return n }

// OhmsLawVoltage returns I R in volt. current in ampere, resistance in ohm (not negative).
func OhmsLawVoltage(current, resistance float64) (float64, error) {
	return calc(nm("current", "resistance"), lims(free, notNegative),
		func(v []float64) float64 { return v[0] * v[1] }, current, resistance)
}

// OhmsLawCurrent returns V / R in ampere. resistance above 0.
func OhmsLawCurrent(voltage, resistance float64) (float64, error) {
	return calc(nm("voltage", "resistance"), lims(free, positive),
		func(v []float64) float64 { return v[0] / v[1] }, voltage, resistance)
}

// OhmsLawResistance returns V / I in ohm. current above 0.
func OhmsLawResistance(voltage, current float64) (float64, error) {
	return calc(nm("voltage", "current"), lims(free, positive),
		func(v []float64) float64 { return v[0] / v[1] }, voltage, current)
}

// PowerFromVoltage returns V^2 / R in watt. resistance above 0.
func PowerFromVoltage(voltage, resistance float64) (float64, error) {
	return calc(nm("voltage", "resistance"), lims(free, positive),
		func(v []float64) float64 { return v[0] * v[0] / v[1] }, voltage, resistance)
}

// PowerFromCurrent returns I^2 R in watt. resistance not negative.
func PowerFromCurrent(current, resistance float64) (float64, error) {
	return calc(nm("current", "resistance"), lims(free, notNegative),
		func(v []float64) float64 { return v[0] * v[0] * v[1] }, current, resistance)
}

// checkSlice checks a non-empty slice, naming the argument "values".
func checkSlice(values []float64, l limit) error {
	if len(values) == 0 {
		return &Error{ErrEmpty, "values", "must not be empty"}
	}
	for _, x := range values {
		if err := check("values", x, l); err != nil {
			return err
		}
	}
	return nil
}

// Series returns the sum of resistances in ohm. Values not negative, at least one.
func Series(values []float64) (float64, error) {
	if err := checkSlice(values, notNegative); err != nil {
		return 0, err
	}
	s := 0.0
	for _, x := range values {
		s += x
	}
	return result(s)
}

// Parallel returns 1 / sum(1 / x) in ohm. Values above 0, at least one.
func Parallel(values []float64) (float64, error) {
	if err := checkSlice(values, positive); err != nil {
		return 0, err
	}
	s := 0.0
	for _, x := range values {
		s += 1 / x
	}
	if math.IsInf(s, 0) || s <= 0 {
		return 0, &Error{ErrResult, "values", "give a result that is not finite"}
	}
	return result(1 / s)
}

// CapacitorsSeries returns the series capacitance in farad.
func CapacitorsSeries(values []float64) (float64, error) { return Parallel(values) }

// CapacitorsParallel returns the parallel capacitance in farad.
func CapacitorsParallel(values []float64) (float64, error) { return Series(values) }

func split(name string, names []string, vIn, a, b float64) (float64, error) {
	if err := checkAll(names, []float64{vIn, a, b}, lims(free, notNegative, notNegative)); err != nil {
		return 0, err
	}
	if a+b == 0 {
		return 0, &Error{ErrZeroSum, name, "must not be 0 when the other resistance is 0"}
	}
	return result(vIn * b / (a + b))
}

// VoltageDivider returns v_in r_bottom / (r_top + r_bottom) in volt.
func VoltageDivider(vIn, rTop, rBottom float64) (float64, error) {
	return split("r_bottom", nm("v_in", "r_top", "r_bottom"), vIn, rTop, rBottom)
}

// CurrentDivider returns the current in r_branch, i_in r_other / (r_branch + r_other), in ampere.
func CurrentDivider(iIn, rBranch, rOther float64) (float64, error) {
	return split("r_other", nm("i_in", "r_branch", "r_other"), iIn, rBranch, rOther)
}
