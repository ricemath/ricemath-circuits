package circuits

import "math"

// ReactanceCapacitor returns 1 / (2 pi f C) in ohm. Both arguments above 0.
func ReactanceCapacitor(frequencyHz, capacitanceF float64) (float64, error) {
	return calc(nm("frequency_hz", "capacitance_f"), lims(positive, positive),
		func(v []float64) float64 { return 1 / (tau * v[0] * v[1]) }, frequencyHz, capacitanceF)
}

// ReactanceInductor returns 2 pi f L in ohm. Both arguments not negative.
func ReactanceInductor(frequencyHz, inductanceH float64) (float64, error) {
	return calc(nm("frequency_hz", "inductance_h"), lims(notNegative, notNegative),
		func(v []float64) float64 { return tau * v[0] * v[1] }, frequencyHz, inductanceH)
}

// RcTimeConstant returns R C in second.
func RcTimeConstant(r, c float64) (float64, error) {
	return calc(nm("r", "c"), lims(positive, positive),
		func(v []float64) float64 { return v[0] * v[1] }, r, c)
}

// RlTimeConstant returns L / R in second.
func RlTimeConstant(inductanceH, r float64) (float64, error) {
	return calc(nm("inductance_h", "r"), lims(positive, positive),
		func(v []float64) float64 { return v[0] / v[1] }, inductanceH, r)
}

// RcChargeVoltage returns v_in (1 - exp(-t / (R C))) in volt.
func RcChargeVoltage(vIn, r, c, timeS float64) (float64, error) {
	return calc(nm("v_in", "r", "c", "time_s"), lims(free, positive, positive, notNegative),
		func(v []float64) float64 { return -v[0] * math.Expm1(-v[3]/(v[1]*v[2])) }, vIn, r, c, timeS)
}

// RcDischargeVoltage returns v_start exp(-t / (R C)) in volt.
func RcDischargeVoltage(vStart, r, c, timeS float64) (float64, error) {
	return calc(nm("v_start", "r", "c", "time_s"), lims(free, positive, positive, notNegative),
		func(v []float64) float64 { return v[0] * math.Exp(-v[3]/(v[1]*v[2])) }, vStart, r, c, timeS)
}

// RcCutoffHz returns 1 / (2 pi R C) in hertz.
func RcCutoffHz(r, c float64) (float64, error) {
	return calc(nm("r", "c"), lims(positive, positive),
		func(v []float64) float64 { return 1 / (tau * v[0] * v[1]) }, r, c)
}

// RlCutoffHz returns R / (2 pi L) in hertz.
func RlCutoffHz(r, inductanceH float64) (float64, error) {
	return calc(nm("r", "inductance_h"), lims(positive, positive),
		func(v []float64) float64 { return v[0] / (tau * v[1]) }, r, inductanceH)
}

// filter checks f, R, C and gives f of x = 2 pi f R C, which must be finite.
func filter(frequencyHz, r, c float64, f func(x float64) float64) (float64, error) {
	if err := checkAll(nm("frequency_hz", "r", "c"), []float64{frequencyHz, r, c},
		lims(notNegative, positive, positive)); err != nil {
		return 0, err
	}
	x, err := result(tau * frequencyHz * r * c)
	if err != nil {
		return 0, err
	}
	return f(x), nil
}

// RcLowpassGain returns 1 / sqrt(1 + x^2), x = 2 pi f R C, a number from 0 to 1.
func RcLowpassGain(frequencyHz, r, c float64) (float64, error) {
	return filter(frequencyHz, r, c, func(x float64) float64 { return 1 / math.Sqrt(1+x*x) })
}

// RcHighpassGain returns x / sqrt(1 + x^2), x = 2 pi f R C, a number from 0 to 1.
func RcHighpassGain(frequencyHz, r, c float64) (float64, error) {
	return filter(frequencyHz, r, c, func(x float64) float64 { return x / math.Sqrt(1+x*x) })
}

// RcLowpassPhaseRad returns -atan(x) in radian.
func RcLowpassPhaseRad(frequencyHz, r, c float64) (float64, error) {
	return filter(frequencyHz, r, c, func(x float64) float64 { return -math.Atan(x) })
}

// RcHighpassPhaseRad returns pi/2 - atan(x) in radian.
func RcHighpassPhaseRad(frequencyHz, r, c float64) (float64, error) {
	return filter(frequencyHz, r, c, func(x float64) float64 { return math.Pi/2 - math.Atan(x) })
}

// LcResonanceHz returns 1 / (2 pi sqrt(L C)) in hertz.
func LcResonanceHz(inductanceH, capacitanceF float64) (float64, error) {
	return calc(nm("inductance_h", "capacitance_f"), lims(positive, positive),
		func(v []float64) float64 { return 1 / (tau * math.Sqrt(v[0]*v[1])) }, inductanceH, capacitanceF)
}

// QualityFactorSeries returns sqrt(L / C) / R.
func QualityFactorSeries(r, inductanceH, capacitanceF float64) (float64, error) {
	return calc(nm("r", "inductance_h", "capacitance_f"), lims(positive, positive, positive),
		func(v []float64) float64 { return math.Sqrt(v[1]/v[2]) / v[0] }, r, inductanceH, capacitanceF)
}

// BandwidthHz returns center_hz / q in hertz.
func BandwidthHz(centerHz, q float64) (float64, error) {
	return calc(nm("center_hz", "q"), lims(positive, positive),
		func(v []float64) float64 { return v[0] / v[1] }, centerHz, q)
}

// CapacitorEnergyJ returns C V^2 / 2 in joule.
func CapacitorEnergyJ(capacitanceF, voltage float64) (float64, error) {
	return calc(nm("capacitance_f", "voltage"), lims(notNegative, free),
		func(v []float64) float64 { return 0.5 * v[0] * v[1] * v[1] }, capacitanceF, voltage)
}

// InductorEnergyJ returns L I^2 / 2 in joule.
func InductorEnergyJ(inductanceH, current float64) (float64, error) {
	return calc(nm("inductance_h", "current"), lims(notNegative, free),
		func(v []float64) float64 { return 0.5 * v[0] * v[1] * v[1] }, inductanceH, current)
}
