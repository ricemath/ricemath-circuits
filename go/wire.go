package circuits

import "math"

// Ported from src/wire.rs: wire gauges (AWG) and the resistance of a wire.

const (
	minGauge = -3
	maxGauge = 60
)

func checkGauge(gauge int) error {
	if gauge < minGauge || gauge > maxGauge {
		return &Error{ErrNotPositive, "gauge", "must be from -3 (4/0) to 60; 1/0 is 0, 2/0 is -1, 3/0 is -2"}
	}
	return nil
}

func awgDiameter(n float64) float64 { return 127.0 / 1000.0 * math.Pow(92, (36-n)/39) }

// AwgDiameterMm returns the diameter in millimetre of an AWG gauge from -3 (4/0) to 60.
func AwgDiameterMm(gauge int) (float64, error) {
	if err := checkGauge(gauge); err != nil {
		return 0, err
	}
	return awgDiameter(float64(gauge)), nil
}

// AwgAreaMm2 returns the area pi / 4 d^2 in square millimetre of an AWG gauge from -3 to 60.
func AwgAreaMm2(gauge int) (float64, error) {
	d, err := AwgDiameterMm(gauge)
	if err != nil {
		return 0, err
	}
	return math.Pi / 4 * d * d, nil
}

func awgRange() (float64, float64) { return awgDiameter(maxGauge), awgDiameter(minGauge) }

// AwgFromDiameterMm returns the (fractional) AWG gauge of a diameter in millimetre, from that of
// gauge 60 to that of gauge -3.
func AwgFromDiameterMm(diameterMm float64) (float64, error) {
	if math.IsNaN(diameterMm) || math.IsInf(diameterMm, 0) {
		return 0, &Error{ErrNotFinite, "diameter_mm", "must be finite"}
	}
	lo, hi := awgRange()
	if !(diameterMm >= lo && diameterMm <= hi) {
		return 0, &Error{ErrNotPositive, "diameter_mm", "must be from the diameter of gauge 60 to that of gauge -3 (4/0)"}
	}
	return 36 - 39*math.Log(diameterMm/(127.0/1000.0))/math.Log(92), nil
}

// AwgFromDiameterMmU is AwgFromDiameterMm for a measured diameter.
func AwgFromDiameterMmU(diameterMm Measured) (Uncertain, error) {
	p, err := AwgFromDiameterMmPropagate([]float64{diameterMm.Value}, []float64{diameterMm.StdDev}, nil)
	return p.Output, err
}

// AwgFromDiameterMmPropagate gives the result, the exact gradient and a correlation matrix of one input.
func AwgFromDiameterMmPropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	if err := checkProp(nm("diameter_mm"), stdDevs, correlation); err != nil {
		return Propagated{}, err
	}
	if len(values) != 1 {
		return Propagated{}, &Error{ErrEmpty, "values", "must have one entry for each input"}
	}
	value, err := AwgFromDiameterMm(values[0])
	if err != nil {
		return Propagated{}, err
	}
	g := []float64{-39 / (math.Log(92) * values[0])}
	sd, err := stdDev(g, stdDevs, correlation)
	if err != nil {
		return Propagated{}, err
	}
	lo, hi := awgRange()
	var w *Warning
	if a, b := values[0]-2*stdDevs[0], values[0]+2*stdDevs[0]; a < lo || b > hi {
		w = &Warning{"near_limit", "diameter_mm"}
	}
	return Propagated{Uncertain{value, sd, w}, g}, nil
}

var wireForm = form{nm("length_m", "area_m2", "resistivity_ohm_m"), lims(notNegative, positive, notNegative),
	func(v []float64) (float64, error) {
		r := v[2] * v[0] / v[1]
		if math.IsNaN(r) || math.IsInf(r, 0) {
			return 0, &Error{ErrResult, "length_m", "gives a resistance that is not finite"}
		}
		return r, nil
	},
	func(v []float64) []float64 {
		r := v[2] * v[0] / v[1]
		return []float64{v[2] / v[1], -r / v[1], v[0] / v[1]}
	}}

// WireResistance returns rho L / A in ohm. length_m and resistivity_ohm_m not negative, area_m2 above 0.
func WireResistance(lengthM, areaM2, resistivityOhmM float64) (float64, error) {
	return wireForm.plain(lengthM, areaM2, resistivityOhmM)
}

// WireResistanceU is WireResistance for measured inputs.
func WireResistanceU(lengthM, areaM2, resistivityOhmM Measured) (Uncertain, error) {
	return wireForm.u(lengthM, areaM2, resistivityOhmM)
}

// WireResistancePropagate gives the result, the exact gradient and correlated inputs.
func WireResistancePropagate(values, stdDevs []float64, correlation [][]float64) (Propagated, error) {
	return wireForm.propagate(values, stdDevs, correlation)
}
