package circuits

import "math"

// WireCircuit selects the conductors of a resistive load.
type WireCircuit int

const (
	// TwoWire is a go and return conductor for direct current or one phase.
	TwoWire WireCircuit = iota
	// ThreePhase is a balanced three-phase load with a line-to-line supply voltage.
	ThreePhase
)

func wireDropForm(circuit WireCircuit) (formSet, error) {
	k, loss := 2.0, 2.0
	switch circuit {
	case TwoWire:
	case ThreePhase:
		k, loss = math.Sqrt(3), 3
	default:
		return formSet{}, &Error{ErrNotPositive, "circuit", "must be TwoWire or ThreePhase"}
	}
	return formSet{
		nm("current_a", "length_m", "area_mm2", "resistivity_ohm_m", "v_supply"),
		lims(notNegative, notNegative, positive, positive, positive),
		func(v []float64) ([]float64, error) {
			r, err := WireResistance(v[1], v[2]*1e-6, v[3])
			if err != nil {
				return nil, err
			}
			drop := k * v[0] * r
			if math.IsNaN(drop) || math.IsInf(drop, 0) || drop >= v[4] {
				return nil, &Error{ErrResult, "length_m", "gives area_mm2 voltage drop that is not less than v_supply"}
			}
			out := []float64{r, drop, 100 * drop / v[4], v[4] - drop, loss * v[0] * v[0] * r}
			for _, x := range out {
				if _, err := result(x); err != nil {
					return nil, err
				}
			}
			return out, nil
		},
		func(v []float64) [][]float64 {
			area := v[2] * 1e-6
			r := v[3] * v[1] / area
			dr := []float64{0, v[3] / area, -r / v[2], v[1] / area, 0}
			dd, dl := make([]float64, 5), make([]float64, 5)
			for i := 1; i <= 3; i++ {
				dd[i] = k * v[0] * dr[i]
				dl[i] = loss * v[0] * v[0] * dr[i]
			}
			dd[0], dl[0] = k*r, 2*loss*v[0]*r
			dp, dv := make([]float64, 5), make([]float64, 5)
			for i := 0; i < 4; i++ {
				dp[i], dv[i] = 100*dd[i]/v[4], -dd[i]
			}
			dp[4], dv[4] = -100*(k*v[0]*r)/(v[4]*v[4]), 1
			return [][]float64{dr, dd, dp, dv, dl}
		},
	}, nil
}

// WireVoltageDropU returns resistance (ohm), drop (volt), drop (percent), load
// voltage (volt) and conductor loss (watt), in that order, for independent inputs.
// Length is one way in metre; area is square millimetre and resistivity is ohm metre.
// The nominal drop must be below the supply voltage.
func WireVoltageDropU(currentA, lengthM, areaMm2, resistivityOhmM, vSupply Measured, circuit WireCircuit) ([5]Uncertain, error) {
	f, err := wireDropForm(circuit)
	if err != nil {
		return [5]Uncertain{}, err
	}
	p, err := f.u(currentA, lengthM, areaMm2, resistivityOhmM, vSupply)
	if err != nil {
		return [5]Uncertain{}, err
	}
	var out [5]Uncertain
	copy(out[:], p)
	return out, nil
}
