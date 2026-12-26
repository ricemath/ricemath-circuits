package circuits

import "math"

// Ported from src/network.rs and src/reactance.rs.

func gcd(a, b uint64) uint64 {
	for b != 0 {
		a, b = b, a%b
	}
	return a
}

// ParallelExact returns the exact parallel value 1 / sum(1 / x) of integer resistances as a
// fraction in lowest terms (numerator, denominator). Values above 0, at least one; the fraction
// must fit in uint64.
func ParallelExact(values []uint64) (uint64, uint64, error) {
	if len(values) == 0 {
		return 0, 0, &Error{ErrEmpty, "values", "must not be empty"}
	}
	overflow := &Error{ErrResult, "values", "give a fraction that does not fit in u64"}
	// The sum of the reciprocals is n / d, kept in lowest terms with 128-bit steps by big-free math.
	n, d := uint64(0), uint64(1)
	for _, x := range values {
		if x == 0 {
			return 0, 0, &Error{ErrNotPositive, "values", "must be above 0"}
		}
		// num = n x + d, den = d x, checked against uint64 overflow.
		hi, lo := mul64(n, x)
		num, carry := lo+d, uint64(0)
		if num < lo {
			carry = 1
		}
		hd, den := mul64(d, x)
		if hi != 0 || carry != 0 || hd != 0 {
			return 0, 0, overflow
		}
		g := gcd(num, den)
		n, d = num/g, den/g
	}
	return d, n, nil
}

// mul64 returns the 128-bit product of a and b as high and low words.
func mul64(a, b uint64) (hi, lo uint64) {
	const m = 1<<32 - 1
	a0, a1, b0, b1 := a&m, a>>32, b&m, b>>32
	w0 := a0 * b0
	t := a1*b0 + w0>>32
	w1, w2 := t&m, t>>32
	w1 += a0 * b1
	return a1*b1 + w2 + w1>>32, a * b
}

var (
	loadedForm = form{nm("v_in", "r_top", "r_bottom", "r_load"), lims(free, notNegative, positive, positive),
		func(v []float64) (float64, error) {
			n := v[2] * v[3]
			return resultOK(v[0] * n / (v[1]*(v[2]+v[3]) + n))
		},
		func(v []float64) []float64 {
			vin, rt, rb, rl := v[0], v[1], v[2], v[3]
			n := rb * rl
			d := rt*(rb+rl) + n
			d2 := d * d
			return []float64{n / d, -vin * n * (rb + rl) / d2, vin * (rl*d - n*(rt+rl)) / d2,
				vin * (rb*d - n*(rt+rb)) / d2}
		}}
	bridgeForm = form{nm("v_in", "r1", "r2", "r3", "r4"), lims(free, positive, positive, positive, positive),
		func(v []float64) (float64, error) {
			return resultOK(v[0] * (v[3]/(v[1]+v[3]) - v[4]/(v[2]+v[4])))
		},
		func(v []float64) []float64 {
			vin, r1, r2, r3, r4 := v[0], v[1], v[2], v[3], v[4]
			l, r := (r1+r3)*(r1+r3), (r2+r4)*(r2+r4)
			return []float64{r3/(r1+r3) - r4/(r2+r4), -vin * r3 / l, vin * r4 / r, vin * r1 / l, -vin * r2 / r}
		}}
	unknownForm = form{nm("r1", "r2", "r3"), lims(positive, positive, positive),
		func(v []float64) (float64, error) { return resultOK(v[1] * v[2] / v[0]) },
		func(v []float64) []float64 {
			x := v[1] * v[2] / v[0]
			return []float64{-x / v[0], x / v[1], x / v[2]}
		}}
	ttvForm = form{nm("v_in", "r", "c", "v_target"), lims(free, positive, positive, free),
		func(v []float64) (float64, error) {
			if v[0] == 0 {
				return 0, &Error{ErrNotPositive, "v_in", "must not be 0"}
			}
			q := v[3] / v[0]
			if !(q >= 0 && q < 1) {
				return 0, &Error{ErrNegative, "v_target", "must have the sign of v_in and a smaller magnitude"}
			}
			return resultOK(-v[1] * v[2] * math.Log1p(-q))
		},
		func(v []float64) []float64 {
			tau := v[1] * v[2]
			q := v[3] / v[0]
			t := -tau * math.Log1p(-q)
			k := tau / (1 - q)
			return []float64{-k * q / v[0], t / v[1], t / v[2], k / v[0]}
		}}
	qpForm = form{nm("r", "inductance_h", "capacitance_f"), lims(positive, positive, positive),
		func(v []float64) (float64, error) { return resultOK(v[0] * math.Sqrt(v[2]/v[1])) },
		func(v []float64) []float64 {
			q := v[0] * math.Sqrt(v[2]/v[1])
			return []float64{q / v[0], -q / (2 * v[1]), q / (2 * v[2])}
		}}
	d2wForm = formSet{nm("r_ab", "r_bc", "r_ca"), lims(positive, positive, positive),
		func(v []float64) ([]float64, error) {
			s := v[0] + v[1] + v[2]
			return finiteAll(v[0]*v[2]/s, v[0]*v[1]/s, v[1]*v[2]/s)
		},
		func(v []float64) [][]float64 {
			ab, bc, ca := v[0], v[1], v[2]
			s := ab + bc + ca
			s2 := s * s
			return [][]float64{
				{ca * (bc + ca) / s2, -ab * ca / s2, ab * (ab + bc) / s2},
				{bc * (bc + ca) / s2, ab * (ab + ca) / s2, -ab * bc / s2},
				{-bc * ca / s2, ca * (ab + ca) / s2, bc * (ab + bc) / s2}}
		}}
	w2dForm = formSet{nm("r_a", "r_b", "r_c"), lims(positive, positive, positive),
		func(v []float64) ([]float64, error) {
			p := v[0]*v[1] + v[1]*v[2] + v[2]*v[0]
			return finiteAll(p/v[2], p/v[0], p/v[1])
		},
		func(v []float64) [][]float64 {
			a, b, c := v[0], v[1], v[2]
			return [][]float64{
				{(b + c) / c, (a + c) / c, -(a * b) / (c * c)},
				{-(b * c) / (a * a), (c + a) / a, (b + a) / a},
				{(c + b) / b, -(c * a) / (b * b), (a + b) / b}}
		}}
	zsForm = formSet{nm("frequency_hz", "r", "inductance_h", "capacitance_f"),
		lims(positive, notNegative, notNegative, positive), zCore(zSeries), zJac(zSeries)}
	zpForm = formSet{nm("frequency_hz", "r", "inductance_h", "capacitance_f"),
		lims(positive, positive, positive, positive), zCore(zParallel), zJac(zParallel)}
)

func finiteAll(x ...float64) ([]float64, error) {
	for _, y := range x {
		if _, err := result(y); err != nil {
			return nil, err
		}
	}
	return x, nil
}

// Impedance is a complex impedance: real and imaginary part and magnitude in ohm, phase in radian.
type Impedance struct{ Real, Imag, Magnitude, PhaseRad float64 }

func polar(re, im float64, dre, dim []float64) ([]float64, [][]float64) {
	mag := math.Hypot(re, im)
	jac := [][]float64{dre, dim, make([]float64, 4), make([]float64, 4)}
	for i := 0; i < 4; i++ {
		jac[2][i] = (re*dre[i] + im*dim[i]) / mag
		jac[3][i] = (re*dim[i] - im*dre[i]) / (mag * mag)
	}
	return []float64{re, im, mag, math.Atan2(im, re)}, jac
}

func zSeries(v []float64) ([]float64, [][]float64) {
	f, r, l, c := v[0], v[1], v[2], v[3]
	w := tau * f
	x := w*l - 1/(w*c)
	dx := []float64{tau*l + 1/(tau*f*f*c), 0, w, 1 / (w * c * c)}
	return polar(r, x, []float64{0, 1, 0, 0}, dx)
}

func zParallel(v []float64) ([]float64, [][]float64) {
	f, r, l, c := v[0], v[1], v[2], v[3]
	w := tau * f
	g := 1 / r
	b := w*c - 1/(w*l)
	dg := []float64{0, -g * g, 0, 0}
	db := []float64{tau*c + 1/(tau*f*f*l), 0, 1 / (w * l * l), w}
	d := g*g + b*b
	dre, dim := make([]float64, 4), make([]float64, 4)
	for i := range dg {
		dd := 2*g*dg[i] + 2*b*db[i]
		dre[i] = dg[i]/d - g*dd/(d*d)
		dim[i] = -db[i]/d + b*dd/(d*d)
	}
	return polar(g/d, -b/d, dre, dim)
}

func zCore(shape func([]float64) ([]float64, [][]float64)) func([]float64) ([]float64, error) {
	return func(v []float64) ([]float64, error) { o, _ := shape(v); return finiteAll(o...) }
}

func zJac(shape func([]float64) ([]float64, [][]float64)) func([]float64) [][]float64 {
	return func(v []float64) [][]float64 { _, j := shape(v); return j }
}

func toImpedance(o []float64) Impedance { return Impedance{o[0], o[1], o[2], o[3]} }

func impedance(f formSet, vals ...float64) (Impedance, error) {
	if err := checkAll(f.names, vals, f.lims); err != nil {
		return Impedance{}, err
	}
	o, err := f.core(vals)
	if err != nil {
		return Impedance{}, err
	}
	return toImpedance(o), nil
}

func triple(f formSet, vals ...float64) ([3]float64, error) {
	if err := checkAll(f.names, vals, f.lims); err != nil {
		return [3]float64{}, err
	}
	o, err := f.core(vals)
	if err != nil {
		return [3]float64{}, err
	}
	return [3]float64{o[0], o[1], o[2]}, nil
}

func plain(f form, vals ...float64) (float64, error) {
	if err := checkAll(f.names, vals, f.lims); err != nil {
		return 0, err
	}
	return f.core(vals)
}

// VoltageDividerLoaded returns the output volt of a divider with a load resistance in parallel
// with r_bottom: v_in (r_bottom || r_load) / (r_top + r_bottom || r_load).
func VoltageDividerLoaded(vIn, rTop, rBottom, rLoad float64) (float64, error) {
	return plain(loadedForm, vIn, rTop, rBottom, rLoad)
}

// VoltageDividerLoadedU is VoltageDividerLoaded for measured inputs.
func VoltageDividerLoadedU(vIn, rTop, rBottom, rLoad Measured) (Uncertain, error) {
	return loadedForm.u(vIn, rTop, rBottom, rLoad)
}

// VoltageDividerLoadedPropagate gives the result, the exact gradient and correlated inputs.
func VoltageDividerLoadedPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return loadedForm.propagate(values, stdDevs, correlation)
}

// WheatstoneVoltage returns the bridge output v_in (r3 / (r1 + r3) - r4 / (r2 + r4)) in volt.
func WheatstoneVoltage(vIn, r1, r2, r3, r4 float64) (float64, error) {
	return plain(bridgeForm, vIn, r1, r2, r3, r4)
}

// WheatstoneVoltageU is WheatstoneVoltage for measured inputs.
func WheatstoneVoltageU(vIn, r1, r2, r3, r4 Measured) (Uncertain, error) {
	return bridgeForm.u(vIn, r1, r2, r3, r4)
}

// WheatstoneVoltagePropagate gives the result, the exact gradient and correlated inputs.
func WheatstoneVoltagePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return bridgeForm.propagate(values, stdDevs, correlation)
}

// WheatstoneUnknown returns r2 r3 / r1 in ohm, the unknown resistance of a balanced bridge.
func WheatstoneUnknown(r1, r2, r3 float64) (float64, error) { return plain(unknownForm, r1, r2, r3) }

// WheatstoneUnknownU is WheatstoneUnknown for measured inputs.
func WheatstoneUnknownU(r1, r2, r3 Measured) (Uncertain, error) { return unknownForm.u(r1, r2, r3) }

// WheatstoneUnknownPropagate gives the result, the exact gradient and correlated inputs.
func WheatstoneUnknownPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return unknownForm.propagate(values, stdDevs, correlation)
}

// RcTimeToVoltage returns the time in second that an RC circuit needs to reach v_target from 0
// with the source v_in: -R C ln(1 - v_target / v_in).
func RcTimeToVoltage(vIn, r, c, vTarget float64) (float64, error) {
	return plain(ttvForm, vIn, r, c, vTarget)
}

// RcTimeToVoltageU is RcTimeToVoltage for measured inputs.
func RcTimeToVoltageU(vIn, r, c, vTarget Measured) (Uncertain, error) {
	return ttvForm.u(vIn, r, c, vTarget)
}

// RcTimeToVoltagePropagate gives the result, the exact gradient and correlated inputs.
func RcTimeToVoltagePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return ttvForm.propagate(values, stdDevs, correlation)
}

// QualityFactorParallel returns R sqrt(C / L), the quality factor of a parallel RLC circuit.
func QualityFactorParallel(r, inductanceH, capacitanceF float64) (float64, error) {
	return plain(qpForm, r, inductanceH, capacitanceF)
}

// QualityFactorParallelU is QualityFactorParallel for measured inputs.
func QualityFactorParallelU(r, inductanceH, capacitanceF Measured) (Uncertain, error) {
	return qpForm.u(r, inductanceH, capacitanceF)
}

// QualityFactorParallelPropagate gives the result, the exact gradient and correlated inputs.
func QualityFactorParallelPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return qpForm.propagate(values, stdDevs, correlation)
}

// DeltaToWye returns the wye resistances [r_a, r_b, r_c] in ohm of a delta r_ab, r_bc, r_ca.
func DeltaToWye(rAB, rBC, rCA float64) ([3]float64, error) { return triple(d2wForm, rAB, rBC, rCA) }

// DeltaToWyeU is DeltaToWye for measured inputs.
func DeltaToWyeU(rAB, rBC, rCA Measured) ([]Uncertain, error) { return d2wForm.u(rAB, rBC, rCA) }

// DeltaToWyePropagate gives the outputs, the exact Jacobian and correlated inputs.
func DeltaToWyePropagate(values, stdDevs []float64, correlation [][]float64) (PropagatedSet, error) {
	return d2wForm.propagate(values, stdDevs, correlation)
}

// WyeToDelta returns the delta resistances [r_ab, r_bc, r_ca] in ohm of a wye r_a, r_b, r_c.
func WyeToDelta(rA, rB, rC float64) ([3]float64, error) { return triple(w2dForm, rA, rB, rC) }

// WyeToDeltaU is WyeToDelta for measured inputs.
func WyeToDeltaU(rA, rB, rC Measured) ([]Uncertain, error) { return w2dForm.u(rA, rB, rC) }

// WyeToDeltaPropagate gives the outputs, the exact Jacobian and correlated inputs.
func WyeToDeltaPropagate(values, stdDevs []float64, correlation [][]float64) (PropagatedSet, error) {
	return w2dForm.propagate(values, stdDevs, correlation)
}

// ImpedanceRlcSeries returns the impedance of R, L and C in series at a frequency in hertz.
func ImpedanceRlcSeries(frequencyHz, r, inductanceH, capacitanceF float64) (Impedance, error) {
	return impedance(zsForm, frequencyHz, r, inductanceH, capacitanceF)
}

// ImpedanceRlcSeriesU is ImpedanceRlcSeries for measured inputs; the outputs are real, imag, magnitude, phase.
func ImpedanceRlcSeriesU(f, r, l, c Measured) ([]Uncertain, error) { return zsForm.u(f, r, l, c) }

// ImpedanceRlcSeriesPropagate gives the outputs, the exact Jacobian and correlated inputs.
func ImpedanceRlcSeriesPropagate(values, stdDevs []float64, correlation [][]float64) (PropagatedSet, error) {
	return zsForm.propagate(values, stdDevs, correlation)
}

// ImpedanceRlcParallel returns the impedance of R, L and C in parallel at a frequency in hertz.
func ImpedanceRlcParallel(frequencyHz, r, inductanceH, capacitanceF float64) (Impedance, error) {
	return impedance(zpForm, frequencyHz, r, inductanceH, capacitanceF)
}

// ImpedanceRlcParallelU is ImpedanceRlcParallel for measured inputs; the outputs are real, imag, magnitude, phase.
func ImpedanceRlcParallelU(f, r, l, c Measured) ([]Uncertain, error) { return zpForm.u(f, r, l, c) }

// ImpedanceRlcParallelPropagate gives the outputs, the exact Jacobian and correlated inputs.
func ImpedanceRlcParallelPropagate(values, stdDevs []float64, correlation [][]float64) (PropagatedSet, error) {
	return zpForm.propagate(values, stdDevs, correlation)
}
