package circuits

import "math"

// The _u and _propagate forms of the single-output functions (the gradients are exact formulas
// from src/network.rs and src/reactance.rs).

func xcGrad(v []float64) []float64 {
	x := 1 / (tau * v[0] * v[1])
	return []float64{-x / v[0], -x / v[1]}
}

func qsGrad(v []float64) []float64 {
	q := math.Sqrt(v[1]/v[2]) / v[0]
	return []float64{-q / v[0], q / (2 * v[1]), -q / (2 * v[2])}
}

func fm(names []string, l []limit, core func([]float64) float64, grad func([]float64) []float64) form {
	return form{names, l, func(v []float64) (float64, error) { return resultOK(core(v)) }, grad}
}

var (
	ohmsLawVoltageForm = fm(nm("current", "resistance"), lims(free, notNegative),
		func(v []float64) float64 { return v[0] * v[1] },
		func(v []float64) []float64 { return []float64{v[1], v[0]} })
	ohmsLawCurrentForm = fm(nm("voltage", "resistance"), lims(free, positive),
		func(v []float64) float64 { return v[0] / v[1] },
		func(v []float64) []float64 { return []float64{1 / v[1], -v[0] / (v[1] * v[1])} })
	ohmsLawResistanceForm = fm(nm("voltage", "current"), lims(free, positive),
		func(v []float64) float64 { return v[0] / v[1] },
		func(v []float64) []float64 { return []float64{1 / v[1], -v[0] / (v[1] * v[1])} })
	powerFromVoltageForm = fm(nm("voltage", "resistance"), lims(free, positive),
		func(v []float64) float64 { return v[0] * v[0] / v[1] },
		func(v []float64) []float64 { return []float64{2 * v[0] / v[1], -v[0] * v[0] / (v[1] * v[1])} })
	powerFromCurrentForm = fm(nm("current", "resistance"), lims(free, notNegative),
		func(v []float64) float64 { return v[0] * v[0] * v[1] },
		func(v []float64) []float64 { return []float64{2 * v[0] * v[1], v[0] * v[0]} })
	reactanceCapacitorForm = fm(nm("frequency_hz", "capacitance_f"), lims(positive, positive),
		func(v []float64) float64 { return 1 / (tau * v[0] * v[1]) },
		func(v []float64) []float64 { return xcGrad(v) })
	reactanceInductorForm = fm(nm("frequency_hz", "inductance_h"), lims(notNegative, notNegative),
		func(v []float64) float64 { return tau * v[0] * v[1] },
		func(v []float64) []float64 { return []float64{tau * v[1], tau * v[0]} })
	rcTimeConstantForm = fm(nm("r", "c"), lims(positive, positive),
		func(v []float64) float64 { return v[0] * v[1] },
		func(v []float64) []float64 { return []float64{v[1], v[0]} })
	rlTimeConstantForm = fm(nm("inductance_h", "r"), lims(positive, positive),
		func(v []float64) float64 { return v[0] / v[1] },
		func(v []float64) []float64 { return []float64{1 / v[1], -v[0] / (v[1] * v[1])} })
	qualityFactorSeriesForm = fm(nm("r", "inductance_h", "capacitance_f"), lims(positive, positive, positive),
		func(v []float64) float64 { return math.Sqrt(v[1]/v[2]) / v[0] },
		func(v []float64) []float64 { return qsGrad(v) })
)

// OhmsLawVoltageU is OhmsLawVoltage for measured inputs.
func OhmsLawVoltageU(current, resistance Measured) (Uncertain, error) {
	return ohmsLawVoltageForm.u(current, resistance)
}

// OhmsLawVoltagePropagate gives the result, the exact gradient and correlated inputs.
func OhmsLawVoltagePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return ohmsLawVoltageForm.propagate(values, stdDevs, correlation)
}

// OhmsLawCurrentU is OhmsLawCurrent for measured inputs.
func OhmsLawCurrentU(voltage, resistance Measured) (Uncertain, error) {
	return ohmsLawCurrentForm.u(voltage, resistance)
}

// OhmsLawCurrentPropagate gives the result, the exact gradient and correlated inputs.
func OhmsLawCurrentPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return ohmsLawCurrentForm.propagate(values, stdDevs, correlation)
}

// OhmsLawResistanceU is OhmsLawResistance for measured inputs.
func OhmsLawResistanceU(voltage, current Measured) (Uncertain, error) {
	return ohmsLawResistanceForm.u(voltage, current)
}

// OhmsLawResistancePropagate gives the result, the exact gradient and correlated inputs.
func OhmsLawResistancePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return ohmsLawResistanceForm.propagate(values, stdDevs, correlation)
}

// PowerFromVoltageU is PowerFromVoltage for measured inputs.
func PowerFromVoltageU(voltage, resistance Measured) (Uncertain, error) {
	return powerFromVoltageForm.u(voltage, resistance)
}

// PowerFromVoltagePropagate gives the result, the exact gradient and correlated inputs.
func PowerFromVoltagePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return powerFromVoltageForm.propagate(values, stdDevs, correlation)
}

// PowerFromCurrentU is PowerFromCurrent for measured inputs.
func PowerFromCurrentU(current, resistance Measured) (Uncertain, error) {
	return powerFromCurrentForm.u(current, resistance)
}

// PowerFromCurrentPropagate gives the result, the exact gradient and correlated inputs.
func PowerFromCurrentPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return powerFromCurrentForm.propagate(values, stdDevs, correlation)
}

// ReactanceCapacitorU is ReactanceCapacitor for measured inputs.
func ReactanceCapacitorU(frequencyHz, capacitanceF Measured) (Uncertain, error) {
	return reactanceCapacitorForm.u(frequencyHz, capacitanceF)
}

// ReactanceCapacitorPropagate gives the result, the exact gradient and correlated inputs.
func ReactanceCapacitorPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return reactanceCapacitorForm.propagate(values, stdDevs, correlation)
}

// ReactanceInductorU is ReactanceInductor for measured inputs.
func ReactanceInductorU(frequencyHz, inductanceH Measured) (Uncertain, error) {
	return reactanceInductorForm.u(frequencyHz, inductanceH)
}

// ReactanceInductorPropagate gives the result, the exact gradient and correlated inputs.
func ReactanceInductorPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return reactanceInductorForm.propagate(values, stdDevs, correlation)
}

// RcTimeConstantU is RcTimeConstant for measured inputs.
func RcTimeConstantU(r, c Measured) (Uncertain, error) { return rcTimeConstantForm.u(r, c) }

// RcTimeConstantPropagate gives the result, the exact gradient and correlated inputs.
func RcTimeConstantPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rcTimeConstantForm.propagate(values, stdDevs, correlation)
}

// RlTimeConstantU is RlTimeConstant for measured inputs.
func RlTimeConstantU(inductanceH, r Measured) (Uncertain, error) {
	return rlTimeConstantForm.u(inductanceH, r)
}

// RlTimeConstantPropagate gives the result, the exact gradient and correlated inputs.
func RlTimeConstantPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return rlTimeConstantForm.propagate(values, stdDevs, correlation)
}

// QualityFactorSeriesU is QualityFactorSeries for measured inputs.
func QualityFactorSeriesU(r, inductanceH, capacitanceF Measured) (Uncertain, error) {
	return qualityFactorSeriesForm.u(r, inductanceH, capacitanceF)
}

// QualityFactorSeriesPropagate gives the result, the exact gradient and correlated inputs.
func QualityFactorSeriesPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return qualityFactorSeriesForm.propagate(values, stdDevs, correlation)
}
