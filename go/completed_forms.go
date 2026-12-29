package circuits

import "math"

// Analytic derivatives follow src/network.rs and src/reactance.rs.
// The cores call the existing plain entry points to preserve their value bits.
func dividerGradient(v []float64) []float64 {
	s := v[1] + v[2]
	return []float64{v[2] / s, -v[0] * v[2] / (s * s), v[0] * v[1] / (s * s)}
}

func chargeGradient(v []float64, discharge bool) []float64 {
	t := v[1] * v[2]
	u := v[3] / t
	e := math.Exp(-u)
	if discharge {
		return []float64{e, v[0] * e * u / v[1], v[0] * e * u / v[2], -v[0] * e / t}
	}
	return []float64{-math.Expm1(-u), -v[0] * e * u / v[1], -v[0] * e * u / v[2], v[0] * e / t}
}

func filterGradient(v []float64, kind string) []float64 {
	x := tau * v[0] * v[1] * v[2]
	s := math.Sqrt(1 + x*x)
	var d float64
	switch kind {
	case "lowpass":
		d = -x / (s * s * s)
	case "highpass":
		d = 1 / (s * s * s)
	default:
		d = -1 / (1 + x*x)
	}
	return []float64{d * (tau * v[1] * v[2]), d * (tau * v[0] * v[2]), d * (tau * v[0] * v[1])}
}

func energyGradient(v []float64) []float64 {
	return []float64{0.5 * v[1] * v[1], v[0] * v[1]}
}

var (
	bandwidthHzForm = form{nm("center_hz", "q"), lims(positive, positive),
		func(v []float64) (float64, error) { return BandwidthHz(v[0], v[1]) },
		func(v []float64) []float64 { return []float64{1 / v[1], -v[0] / (v[1] * v[1])} }}
	capacitorEnergyJForm = form{nm("capacitance_f", "voltage"), lims(notNegative, free),
		func(v []float64) (float64, error) { return CapacitorEnergyJ(v[0], v[1]) }, energyGradient}
	inductorEnergyJForm = form{nm("inductance_h", "current"), lims(notNegative, free),
		func(v []float64) (float64, error) { return InductorEnergyJ(v[0], v[1]) }, energyGradient}
	voltageDividerForm = form{nm("v_in", "r_top", "r_bottom"), lims(free, notNegative, notNegative),
		func(v []float64) (float64, error) { return VoltageDivider(v[0], v[1], v[2]) }, dividerGradient}
	currentDividerForm = form{nm("i_in", "r_branch", "r_other"), lims(free, notNegative, notNegative),
		func(v []float64) (float64, error) { return CurrentDivider(v[0], v[1], v[2]) }, dividerGradient}
	lcResonanceHzForm = form{nm("inductance_h", "capacitance_f"), lims(positive, positive),
		func(v []float64) (float64, error) { return LcResonanceHz(v[0], v[1]) },
		func(v []float64) []float64 {
			f := 1 / (tau * math.Sqrt(v[0]*v[1]))
			return []float64{-f / (2 * v[0]), -f / (2 * v[1])}
		}}
	rcChargeVoltageForm = form{nm("v_in", "r", "c", "time_s"), lims(free, positive, positive, notNegative),
		func(v []float64) (float64, error) { return RcChargeVoltage(v[0], v[1], v[2], v[3]) },
		func(v []float64) []float64 { return chargeGradient(v, false) }}
	rcDischargeVoltageForm = form{nm("v_start", "r", "c", "time_s"), lims(free, positive, positive, notNegative),
		func(v []float64) (float64, error) { return RcDischargeVoltage(v[0], v[1], v[2], v[3]) },
		func(v []float64) []float64 { return chargeGradient(v, true) }}
	rcCutoffHzForm = form{nm("r", "c"), lims(positive, positive),
		func(v []float64) (float64, error) { return RcCutoffHz(v[0], v[1]) }, xcGrad}
	rlCutoffHzForm = form{nm("r", "inductance_h"), lims(positive, positive),
		func(v []float64) (float64, error) { return RlCutoffHz(v[0], v[1]) },
		func(v []float64) []float64 { return []float64{1 / (tau * v[1]), -v[0] / (tau * v[1] * v[1])} }}
	rcLowpassGainForm = form{nm("frequency_hz", "r", "c"), lims(notNegative, positive, positive),
		func(v []float64) (float64, error) { return RcLowpassGain(v[0], v[1], v[2]) },
		func(v []float64) []float64 { return filterGradient(v, "lowpass") }}
	rcHighpassGainForm = form{nm("frequency_hz", "r", "c"), lims(notNegative, positive, positive),
		func(v []float64) (float64, error) { return RcHighpassGain(v[0], v[1], v[2]) },
		func(v []float64) []float64 { return filterGradient(v, "highpass") }}
	rcLowpassPhaseRadForm = form{nm("frequency_hz", "r", "c"), lims(notNegative, positive, positive),
		func(v []float64) (float64, error) { return RcLowpassPhaseRad(v[0], v[1], v[2]) },
		func(v []float64) []float64 { return filterGradient(v, "phase") }}
	rcHighpassPhaseRadForm = form{nm("frequency_hz", "r", "c"), lims(notNegative, positive, positive),
		func(v []float64) (float64, error) { return RcHighpassPhaseRad(v[0], v[1], v[2]) },
		func(v []float64) []float64 { return filterGradient(v, "phase") }}
)

// sliceUncertain follows sum_u and reciprocal_u in src/network.rs.
func sliceUncertain(values []Measured, reciprocal bool) (Uncertain, error) {
	v := make([]float64, len(values))
	for i, m := range values {
		if math.IsNaN(m.StdDev) || math.IsInf(m.StdDev, 0) || m.StdDev < 0 {
			return Uncertain{}, &Error{ErrBadStdDev, "values", "std_dev is negative, infinite or NaN"}
		}
		v[i] = m.Value
	}
	plain, l := Series, notNegative
	if reciprocal {
		plain, l = Parallel, positive
	}
	value, err := plain(v)
	if err != nil {
		return Uncertain{}, err
	}
	variance := 0.0
	var warning *Warning
	for _, m := range values {
		if reciprocal {
			g := value / m.Value
			variance += g * g * g * g * m.StdDev * m.StdDev
		} else {
			variance += m.StdDev * m.StdDev
		}
		low := m.Value - 2*m.StdDev
		if m.StdDev > 0 && (l.open && low <= l.lo || !l.open && low < l.lo) {
			warning = &Warning{"near_limit", "values"}
		}
	}
	sd, err := result(math.Sqrt(variance))
	if err != nil {
		return Uncertain{}, &Error{ErrResult, "std_dev", "gives a result standard deviation that is not finite"}
	}
	return Uncertain{value, sd, warning}, nil
}

// SeriesU returns the sum of independent measured resistances in ohm.
func SeriesU(values []Measured) (Uncertain, error) { return sliceUncertain(values, false) }

// ParallelU returns the parallel resistance of independent measured parts in ohm.
func ParallelU(values []Measured) (Uncertain, error) { return sliceUncertain(values, true) }

// CapacitorsSeriesU returns the series capacitance of independent measured capacitors in farad.
func CapacitorsSeriesU(values []Measured) (Uncertain, error) { return sliceUncertain(values, true) }

// CapacitorsParallelU returns the sum of independent measured capacitances in farad.
func CapacitorsParallelU(values []Measured) (Uncertain, error) { return sliceUncertain(values, false) }

// BandwidthHzU is BandwidthHz for measured inputs.
func BandwidthHzU(centerHz, q Measured) (Uncertain, error) {
	return bandwidthHzForm.u(centerHz, q)
}

// BandwidthHzPropagate gives the result, exact gradient and correlated inputs.
func BandwidthHzPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return bandwidthHzForm.propagate(values, stdDevs, correlation)
}

// CapacitorEnergyJU is CapacitorEnergyJ for measured inputs.
func CapacitorEnergyJU(capacitanceF, voltage Measured) (Uncertain, error) {
	return capacitorEnergyJForm.u(capacitanceF, voltage)
}

// CapacitorEnergyJPropagate gives the result, exact gradient and correlated inputs.
func CapacitorEnergyJPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return capacitorEnergyJForm.propagate(values, stdDevs, correlation)
}

// CurrentDividerU is CurrentDivider for measured inputs.
func CurrentDividerU(iIn, rBranch, rOther Measured) (Uncertain, error) {
	return currentDividerForm.u(iIn, rBranch, rOther)
}

// CurrentDividerPropagate gives the result, exact gradient and correlated inputs.
func CurrentDividerPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return currentDividerForm.propagate(values, stdDevs, correlation)
}

// InductorEnergyJU is InductorEnergyJ for measured inputs.
func InductorEnergyJU(inductanceH, current Measured) (Uncertain, error) {
	return inductorEnergyJForm.u(inductanceH, current)
}

// InductorEnergyJPropagate gives the result, exact gradient and correlated inputs.
func InductorEnergyJPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return inductorEnergyJForm.propagate(values, stdDevs, correlation)
}

// LcResonanceHzU is LcResonanceHz for measured inputs.
func LcResonanceHzU(inductanceH, capacitanceF Measured) (Uncertain, error) {
	return lcResonanceHzForm.u(inductanceH, capacitanceF)
}

// LcResonanceHzPropagate gives the result, exact gradient and correlated inputs.
func LcResonanceHzPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return lcResonanceHzForm.propagate(values, stdDevs, correlation)
}

// RcChargeVoltageU is RcChargeVoltage for measured inputs.
func RcChargeVoltageU(vIn, r, c, timeS Measured) (Uncertain, error) {
	return rcChargeVoltageForm.u(vIn, r, c, timeS)
}

// RcChargeVoltagePropagate gives the result, exact gradient and correlated inputs.
func RcChargeVoltagePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcChargeVoltageForm.propagate(values, stdDevs, correlation)
}

// RcCutoffHzU is RcCutoffHz for measured inputs.
func RcCutoffHzU(r, c Measured) (Uncertain, error) {
	return rcCutoffHzForm.u(r, c)
}

// RcCutoffHzPropagate gives the result, exact gradient and correlated inputs.
func RcCutoffHzPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcCutoffHzForm.propagate(values, stdDevs, correlation)
}

// RcDischargeVoltageU is RcDischargeVoltage for measured inputs.
func RcDischargeVoltageU(vStart, r, c, timeS Measured) (Uncertain, error) {
	return rcDischargeVoltageForm.u(vStart, r, c, timeS)
}

// RcDischargeVoltagePropagate gives the result, exact gradient and correlated inputs.
func RcDischargeVoltagePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcDischargeVoltageForm.propagate(values, stdDevs, correlation)
}

// RcHighpassGainU is RcHighpassGain for measured inputs.
func RcHighpassGainU(frequencyHz, r, c Measured) (Uncertain, error) {
	return rcHighpassGainForm.u(frequencyHz, r, c)
}

// RcHighpassGainPropagate gives the result, exact gradient and correlated inputs.
func RcHighpassGainPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcHighpassGainForm.propagate(values, stdDevs, correlation)
}

// RcHighpassPhaseRadU is RcHighpassPhaseRad for measured inputs.
func RcHighpassPhaseRadU(frequencyHz, r, c Measured) (Uncertain, error) {
	return rcHighpassPhaseRadForm.u(frequencyHz, r, c)
}

// RcHighpassPhaseRadPropagate gives the result, exact gradient and correlated inputs.
func RcHighpassPhaseRadPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcHighpassPhaseRadForm.propagate(values, stdDevs, correlation)
}

// RcLowpassGainU is RcLowpassGain for measured inputs.
func RcLowpassGainU(frequencyHz, r, c Measured) (Uncertain, error) {
	return rcLowpassGainForm.u(frequencyHz, r, c)
}

// RcLowpassGainPropagate gives the result, exact gradient and correlated inputs.
func RcLowpassGainPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcLowpassGainForm.propagate(values, stdDevs, correlation)
}

// RcLowpassPhaseRadU is RcLowpassPhaseRad for measured inputs.
func RcLowpassPhaseRadU(frequencyHz, r, c Measured) (Uncertain, error) {
	return rcLowpassPhaseRadForm.u(frequencyHz, r, c)
}

// RcLowpassPhaseRadPropagate gives the result, exact gradient and correlated inputs.
func RcLowpassPhaseRadPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcLowpassPhaseRadForm.propagate(values, stdDevs, correlation)
}

// RlCutoffHzU is RlCutoffHz for measured inputs.
func RlCutoffHzU(r, inductanceH Measured) (Uncertain, error) {
	return rlCutoffHzForm.u(r, inductanceH)
}

// RlCutoffHzPropagate gives the result, exact gradient and correlated inputs.
func RlCutoffHzPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rlCutoffHzForm.propagate(values, stdDevs, correlation)
}

// VoltageDividerU is VoltageDivider for measured inputs.
func VoltageDividerU(vIn, rTop, rBottom Measured) (Uncertain, error) {
	return voltageDividerForm.u(vIn, rTop, rBottom)
}

// VoltageDividerPropagate gives the result, exact gradient and correlated inputs.
func VoltageDividerPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return voltageDividerForm.propagate(values, stdDevs, correlation)
}
