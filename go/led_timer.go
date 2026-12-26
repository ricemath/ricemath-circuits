package circuits

import (
	"math"
	"strings"
)

// Ported from src/led_timer.rs: LED resistor, 555 timer, operational amplifier, decibel,
// converter and battery formulas. Each function has the plain form, the U form and the
// Propagate form (the gradients are exact formulas).

var (
	ledNames  = nm("v_supply", "v_forward", "current_a")
	ledLimits = lims(free, notNegative, positive)
)

func ledDrop(v []float64) (float64, error) {
	if v[0] > v[1] {
		return v[0] - v[1], nil
	}
	return 0, &Error{ErrNotPositive, "v_supply", "must be above v_forward"}
}

var (
	ledForm = form{ledNames, ledLimits,
		func(v []float64) (float64, error) {
			d, err := ledDrop(v)
			if err != nil {
				return 0, err
			}
			return resultOK(d / v[2])
		},
		func(v []float64) []float64 {
			r := (v[0] - v[1]) / v[2]
			return []float64{1 / v[2], -1 / v[2], -r / v[2]}
		}}
	ledPowerForm = form{ledNames, ledLimits,
		func(v []float64) (float64, error) {
			d, err := ledDrop(v)
			if err != nil {
				return 0, err
			}
			return resultOK(d * v[2])
		},
		func(v []float64) []float64 { return []float64{v[2], -v[2], v[0] - v[1]} }}
	monoForm = fm(nm("r", "c"), lims(positive, positive),
		func(v []float64) float64 { return math.Log(3) * v[0] * v[1] },
		func(v []float64) []float64 { return []float64{math.Log(3) * v[1], math.Log(3) * v[0]} })
	invForm = fm(nm("r_f", "r_in"), lims(notNegative, positive),
		func(v []float64) float64 { return -v[0] / v[1] },
		func(v []float64) []float64 { return []float64{-1 / v[1], v[0] / (v[1] * v[1])} })
	nonForm = fm(nm("r_f", "r_g"), lims(notNegative, positive),
		func(v []float64) float64 { return 1 + v[0]/v[1] },
		func(v []float64) []float64 { return []float64{1 / v[1], -v[0] / (v[1] * v[1])} })
	diffForm = fm(nm("gain", "v_plus", "v_minus"), lims(free, free, free),
		func(v []float64) float64 { return v[0] * (v[1] - v[2]) },
		func(v []float64) []float64 { return []float64{v[1] - v[2], v[0], -v[0]} })
	bwForm = fm(nm("gain_bandwidth_hz", "noise_gain"), lims(positive, positive),
		func(v []float64) float64 { return v[0] / v[1] },
		func(v []float64) []float64 { return []float64{1 / v[1], -v[0] / (v[1] * v[1])} })
	dbPowerForm = fm(nm("ratio"), lims(positive),
		func(v []float64) float64 { return 10 * math.Log10(v[0]) },
		func(v []float64) []float64 { return []float64{10 / (v[0] * math.Ln10)} })
	dbAmplitudeForm = fm(nm("ratio"), lims(positive),
		func(v []float64) float64 { return 20 * math.Log10(v[0]) },
		func(v []float64) []float64 { return []float64{20 / (v[0] * math.Ln10)} })
	powerRatioForm = fm(nm("db"), lims(free),
		func(v []float64) float64 { return math.Pow(10, v[0]/10) },
		func(v []float64) []float64 { return []float64{math.Pow(10, v[0]/10) * math.Ln10 / 10} })
	amplitudeRatioForm = fm(nm("db"), lims(free),
		func(v []float64) float64 { return math.Pow(10, v[0]/20) },
		func(v []float64) []float64 { return []float64{math.Pow(10, v[0]/20) * math.Ln10 / 20} })
	dbmForm = fm(nm("watt"), lims(positive),
		func(v []float64) float64 { return 10 * (math.Log10(v[0]) + 3) },
		func(v []float64) []float64 { return []float64{10 / (v[0] * math.Ln10)} })
	wattForm = fm(nm("dbm"), lims(free),
		func(v []float64) float64 { return math.Pow(10, v[0]/10) / 1e3 },
		func(v []float64) []float64 { return []float64{math.Pow(10, v[0]/10) * math.Ln10 / 10 / 1e3} })
	batteryForm = fm(nm("capacity_ah", "current_a"), lims(positive, positive),
		func(v []float64) float64 { return v[0] / v[1] },
		func(v []float64) []float64 { return []float64{1 / v[1], -v[0] / (v[1] * v[1])} })
	astableForm = formSet{nm("ra", "rb", "c"), lims(positive, positive, positive),
		func(v []float64) ([]float64, error) { return finiteAll(astableOut(v)...) },
		func(v []float64) [][]float64 {
			ra, rb, c := v[0], v[1], v[2]
			t := ra + 2*rb
			p := math.Ln2 * t * c
			dp := []float64{math.Ln2 * c, 2 * math.Ln2 * c, math.Ln2 * t}
			return [][]float64{
				{math.Ln2 * c, math.Ln2 * c, math.Ln2 * (ra + rb)},
				{0, math.Ln2 * c, math.Ln2 * rb},
				dp,
				{-dp[0] / (p * p), -dp[1] / (p * p), -dp[2] / (p * p)},
				{rb / (t * t), -ra / (t * t), 0}}
		}}
)

// one is the plain call of a form with one output.
func (f form) plain(v ...float64) (float64, error) {
	if err := checkAll(f.names, v, f.lims); err != nil {
		return 0, err
	}
	return f.core(v)
}

// LedResistor returns the series resistor (v_supply - v_forward) / current_a in ohm of an LED.
// Volt, volt, ampere; v_forward not negative, current_a above 0, v_supply above v_forward.
func LedResistor(vSupply, vForward, currentA float64) (float64, error) {
	return ledForm.plain(vSupply, vForward, currentA)
}

// LedResistorU is LedResistor for measured inputs.
func LedResistorU(vSupply, vForward, currentA Measured) (Uncertain, error) {
	return ledForm.u(vSupply, vForward, currentA)
}

// LedResistorPropagate gives the result, the exact gradient and correlated inputs.
func LedResistorPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return ledForm.propagate(values, stdDevs, correlation)
}

// LedResistorPowerW returns the power (v_supply - v_forward) current_a in watt that the resistor turns into heat.
func LedResistorPowerW(vSupply, vForward, currentA float64) (float64, error) {
	return ledPowerForm.plain(vSupply, vForward, currentA)
}

// LedResistorPowerWU is LedResistorPowerW for measured inputs.
func LedResistorPowerWU(vSupply, vForward, currentA Measured) (Uncertain, error) {
	return ledPowerForm.u(vSupply, vForward, currentA)
}

// LedResistorPowerWPropagate gives the result, the exact gradient and correlated inputs.
func LedResistorPowerWPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return ledPowerForm.propagate(values, stdDevs, correlation)
}

// Astable555 holds the times of a 555 timer in astable mode.
type Astable555 struct {
	TimeHighS, TimeLowS, PeriodS, FrequencyHz, Duty float64
}

func astableOut(v []float64) []float64 {
	high := math.Ln2 * (v[0] + v[1]) * v[2]
	low := math.Ln2 * v[1] * v[2]
	p := high + low
	return []float64{high, low, p, 1 / p, high / p}
}

func toAstable(o []float64) Astable555 { return Astable555{o[0], o[1], o[2], o[3], o[4]} }

// Timer555Astable returns the times of a 555 timer in astable mode: high ln 2 (ra + rb) c, low
// ln 2 rb c (second), the period, the frequency (hertz) and the duty. ra, rb in ohm, c in farad, all above 0.
func Timer555Astable(ra, rb, c float64) (Astable555, error) {
	v := []float64{ra, rb, c}
	if err := checkAll(astableForm.names, v, astableForm.lims); err != nil {
		return Astable555{}, err
	}
	o, err := astableForm.core(v)
	if err != nil {
		return Astable555{}, err
	}
	return toAstable(o), nil
}

// Timer555AstableU is Timer555Astable for measured inputs; the outputs are high, low, period, frequency, duty.
func Timer555AstableU(ra, rb, c Measured) ([]Uncertain, error) { return astableForm.u(ra, rb, c) }

// Timer555AstablePropagate gives the outputs, the exact Jacobian and correlated inputs.
func Timer555AstablePropagate(values, stdDevs []float64, correlation [][]float64) (PropagatedSet, error) {
	return astableForm.propagate(values, stdDevs, correlation)
}

// Timer555Monostable returns the pulse time ln 3 R C in second. r in ohm, c in farad, both above 0.
func Timer555Monostable(r, c float64) (float64, error) { return monoForm.plain(r, c) }

// Timer555MonostableU is Timer555Monostable for measured inputs.
func Timer555MonostableU(r, c Measured) (Uncertain, error) { return monoForm.u(r, c) }

// Timer555MonostablePropagate gives the result, the exact gradient and correlated inputs.
func Timer555MonostablePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return monoForm.propagate(values, stdDevs, correlation)
}

// nearestESeries gives the value of the E series nearest to value by ratio (src/series.rs).
func nearestESeries(value float64, digits []int, arg string) (float64, error) {
	if !(value >= minSeriesValue && value <= maxSeriesValue) {
		return 0, &Error{ErrResult, arg, "gives a resistor outside 1e-12 to 1e15"}
	}
	below, above := seriesBelow(value, digits), seriesAbove(value, digits)
	if value/below <= above/value {
		return below, nil
	}
	return above, nil
}

// Timer555Parts returns the resistors (ra, rb) in ohm of the E series (a name from "E3" to "E192")
// nearest to the ones that give frequencyHz (hertz) and duty (above 1/2 and below 1) with the
// capacitor c in farad.
func Timer555Parts(frequencyHz, duty float64, series string, c float64) (float64, float64, error) {
	if !(frequencyHz > 0) || math.IsInf(frequencyHz, 0) {
		return 0, 0, rangeError("frequency_hz", frequencyHz, "must be finite and above 0")
	}
	if !(duty > 0.5 && duty < 1) {
		return 0, 0, &Error{ErrNotPositive, "duty", "must be above 1/2 and below 1"}
	}
	if !(c > 0) || math.IsInf(c, 0) {
		return 0, 0, rangeError("c", c, "must be finite and above 0")
	}
	digits, ok := ESeriesDigits[strings.ToUpper(series)]
	if !ok {
		return 0, 0, &Error{ErrEmpty, "series", "must be one of E3, E6, E12, E24, E48, E96, E192"}
	}
	unit := 1 / (math.Ln2 * frequencyHz * c)
	ra, err := nearestESeries((2*duty-1)*unit, digits, "frequency_hz")
	if err != nil {
		return 0, 0, err
	}
	rb, err := nearestESeries((1-duty)*unit, digits, "duty")
	if err != nil {
		return 0, 0, err
	}
	return ra, rb, nil
}

// OpampGainInverting returns the gain -r_f / r_in. r_f not negative, r_in above 0, both in ohm.
func OpampGainInverting(rF, rIn float64) (float64, error) { return invForm.plain(rF, rIn) }

// OpampGainInvertingU is OpampGainInverting for measured inputs.
func OpampGainInvertingU(rF, rIn Measured) (Uncertain, error) { return invForm.u(rF, rIn) }

// OpampGainInvertingPropagate gives the result, the exact gradient and correlated inputs.
func OpampGainInvertingPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return invForm.propagate(values, stdDevs, correlation)
}

// OpampGainNoninverting returns the gain 1 + r_f / r_g. r_f not negative, r_g above 0, both in ohm.
func OpampGainNoninverting(rF, rG float64) (float64, error) { return nonForm.plain(rF, rG) }

// OpampGainNoninvertingU is OpampGainNoninverting for measured inputs.
func OpampGainNoninvertingU(rF, rG Measured) (Uncertain, error) { return nonForm.u(rF, rG) }

// OpampGainNoninvertingPropagate gives the result, the exact gradient and correlated inputs.
func OpampGainNoninvertingPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return nonForm.propagate(values, stdDevs, correlation)
}

// OpampOutputDifference returns gain (v_plus - v_minus) in volt. All inputs finite.
func OpampOutputDifference(gain, vPlus, vMinus float64) (float64, error) {
	return diffForm.plain(gain, vPlus, vMinus)
}

// OpampOutputDifferenceU is OpampOutputDifference for measured inputs.
func OpampOutputDifferenceU(gain, vPlus, vMinus Measured) (Uncertain, error) {
	return diffForm.u(gain, vPlus, vMinus)
}

// OpampOutputDifferencePropagate gives the result, the exact gradient and correlated inputs.
func OpampOutputDifferencePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return diffForm.propagate(values, stdDevs, correlation)
}

// OpampBandwidthHz returns gain_bandwidth_hz / noise_gain in hertz. Both above 0.
func OpampBandwidthHz(gainBandwidthHz, noiseGain float64) (float64, error) {
	return bwForm.plain(gainBandwidthHz, noiseGain)
}

// OpampBandwidthHzU is OpampBandwidthHz for measured inputs.
func OpampBandwidthHzU(gainBandwidthHz, noiseGain Measured) (Uncertain, error) {
	return bwForm.u(gainBandwidthHz, noiseGain)
}

// OpampBandwidthHzPropagate gives the result, the exact gradient and correlated inputs.
func OpampBandwidthHzPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return bwForm.propagate(values, stdDevs, correlation)
}

// DbFromPowerRatio returns 10 log10(ratio) in decibel. ratio above 0.
func DbFromPowerRatio(ratio float64) (float64, error) { return dbPowerForm.plain(ratio) }

// DbFromPowerRatioU is DbFromPowerRatio for measured inputs.
func DbFromPowerRatioU(ratio Measured) (Uncertain, error) { return dbPowerForm.u(ratio) }

// DbFromPowerRatioPropagate gives the result, the exact gradient and correlated inputs.
func DbFromPowerRatioPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return dbPowerForm.propagate(values, stdDevs, correlation)
}

// DbFromAmplitudeRatio returns 20 log10(ratio) in decibel. ratio above 0.
func DbFromAmplitudeRatio(ratio float64) (float64, error) { return dbAmplitudeForm.plain(ratio) }

// DbFromAmplitudeRatioU is DbFromAmplitudeRatio for measured inputs.
func DbFromAmplitudeRatioU(ratio Measured) (Uncertain, error) { return dbAmplitudeForm.u(ratio) }

// DbFromAmplitudeRatioPropagate gives the result, the exact gradient and correlated inputs.
func DbFromAmplitudeRatioPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return dbAmplitudeForm.propagate(values, stdDevs, correlation)
}

// PowerRatioFromDb returns 10^(db / 10), the power ratio of a level in decibel.
func PowerRatioFromDb(db float64) (float64, error) { return powerRatioForm.plain(db) }

// PowerRatioFromDbU is PowerRatioFromDb for measured inputs.
func PowerRatioFromDbU(db Measured) (Uncertain, error) { return powerRatioForm.u(db) }

// PowerRatioFromDbPropagate gives the result, the exact gradient and correlated inputs.
func PowerRatioFromDbPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return powerRatioForm.propagate(values, stdDevs, correlation)
}

// AmplitudeRatioFromDb returns 10^(db / 20), the amplitude ratio of a level in decibel.
func AmplitudeRatioFromDb(db float64) (float64, error) { return amplitudeRatioForm.plain(db) }

// AmplitudeRatioFromDbU is AmplitudeRatioFromDb for measured inputs.
func AmplitudeRatioFromDbU(db Measured) (Uncertain, error) { return amplitudeRatioForm.u(db) }

// AmplitudeRatioFromDbPropagate gives the result, the exact gradient and correlated inputs.
func AmplitudeRatioFromDbPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return amplitudeRatioForm.propagate(values, stdDevs, correlation)
}

// DbmFromWatt returns 10 log10(watt / 1 mW) in dBm. watt above 0.
func DbmFromWatt(watt float64) (float64, error) { return dbmForm.plain(watt) }

// DbmFromWattU is DbmFromWatt for measured inputs.
func DbmFromWattU(watt Measured) (Uncertain, error) { return dbmForm.u(watt) }

// DbmFromWattPropagate gives the result, the exact gradient and correlated inputs.
func DbmFromWattPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return dbmForm.propagate(values, stdDevs, correlation)
}

// WattFromDbm returns 10^(dbm / 10) / 1000, the power in watt of a level in dBm.
func WattFromDbm(dbm float64) (float64, error) { return wattForm.plain(dbm) }

// WattFromDbmU is WattFromDbm for measured inputs.
func WattFromDbmU(dbm Measured) (Uncertain, error) { return wattForm.u(dbm) }

// WattFromDbmPropagate gives the result, the exact gradient and correlated inputs.
func WattFromDbmPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return wattForm.propagate(values, stdDevs, correlation)
}

const maxBits = 24

func checkBits(bits uint32) (float64, error) {
	if bits < 1 || bits > maxBits {
		return 0, &Error{ErrNotPositive, "bits", "must be from 1 to 24"}
	}
	return float64(uint32(1) << bits), nil
}

func checkRef(vRef float64) error {
	if !(vRef > 0) || math.IsInf(vRef, 0) {
		return rangeError("v_ref", vRef, "must be finite and above 0")
	}
	return nil
}

// AdcCode returns the code of an ideal converter: floor(v_in / v_ref 2^bits), at most 2^bits - 1.
// v_in from 0 to v_ref in volt, v_ref above 0 in volt, bits from 1 to 24.
func AdcCode(vIn, vRef float64, bits uint32) (uint32, error) {
	levels, err := checkBits(bits)
	if err != nil {
		return 0, err
	}
	if err := checkRef(vRef); err != nil {
		return 0, err
	}
	if !(vIn >= 0 && vIn <= vRef) {
		if math.IsNaN(vIn) || math.IsInf(vIn, 0) {
			return 0, &Error{ErrNotFinite, "v_in", "must be finite, from 0 to v_ref"}
		}
		return 0, &Error{ErrNegative, "v_in", "must be finite, from 0 to v_ref"}
	}
	code := math.Floor(vIn / vRef * levels)
	if code > levels-1 {
		code = levels - 1
	}
	return uint32(code), nil
}

func checkAdc(code uint32, vRef float64, bits uint32) (float64, error) {
	levels, err := checkBits(bits)
	if err != nil {
		return 0, err
	}
	if err := checkRef(vRef); err != nil {
		return 0, err
	}
	if float64(code) >= levels {
		return 0, &Error{ErrResult, "code", "must be below 2^bits"}
	}
	return levels, nil
}

// AdcVoltage returns code / 2^bits v_ref in volt. code below 2^bits, v_ref above 0, bits from 1 to 24.
func AdcVoltage(code uint32, vRef float64, bits uint32) (float64, error) {
	levels, err := checkAdc(code, vRef, bits)
	if err != nil {
		return 0, err
	}
	return resultOK(float64(code) / levels * vRef)
}

// AdcVoltageU is AdcVoltage for a measured v_ref.
func AdcVoltageU(code uint32, vRef Measured, bits uint32) (Uncertain, error) {
	p, err := AdcVoltagePropagate(code, bits, []float64{vRef.Value}, []float64{vRef.StdDev}, nil)
	return p.Output, err
}

// AdcVoltagePropagate gives the result, the exact gradient (one entry, for v_ref) and a
// correlation matrix of one input.
func AdcVoltagePropagate(code, bits uint32, values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	names, ls := nm("v_ref"), lims(positive)
	if err := checkProp(names, stdDevs, correlation); err != nil {
		return Propagated{}, err
	}
	if len(values) != 1 {
		return Propagated{}, &Error{ErrEmpty, "values", "must have one entry for each input"}
	}
	levels, err := checkAdc(code, values[0], bits)
	if err != nil {
		return Propagated{}, err
	}
	value, err := AdcVoltage(code, values[0], bits)
	if err != nil {
		return Propagated{}, err
	}
	g := []float64{float64(code) / levels}
	sd, err := stdDev(g, stdDevs, correlation)
	if err != nil {
		return Propagated{}, err
	}
	return Propagated{Uncertain{value, sd, nearLimit(names, ls, values, stdDevs)}, g}, nil
}

// BatteryLifeH returns capacity_ah / current_a in hour. Both above 0.
func BatteryLifeH(capacityAh, currentA float64) (float64, error) {
	return batteryForm.plain(capacityAh, currentA)
}

// BatteryLifeHU is BatteryLifeH for measured inputs.
func BatteryLifeHU(capacityAh, currentA Measured) (Uncertain, error) {
	return batteryForm.u(capacityAh, currentA)
}

// BatteryLifeHPropagate gives the result, the exact gradient and correlated inputs.
func BatteryLifeHPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return batteryForm.propagate(values, stdDevs, correlation)
}
