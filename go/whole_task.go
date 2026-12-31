package circuits

// LedResistorChoice is the selected resistor and its operating point in ohm, A and W.
type LedResistorChoice struct {
	ExactOhm, ResistorOhm, RealCurrentA                 float64
	ResistorPowerW, LedPowerW, SupplyPowerW, Efficiency float64
}

// LedResistorFromESeries selects the first standard resistor above the ideal
// value for ledsInSeries LEDs. The real current does not exceed currentA.
func LedResistorFromESeries(vSupply, vForward, currentA float64, ledsInSeries uint32, series string) (LedResistorChoice, error) {
	if ledsInSeries < 1 || ledsInSeries > 1000 {
		return LedResistorChoice{}, &Error{ErrNotPositive, "leds_in_series", "must be from 1 to 1000"}
	}
	if err := checkAll(nm("v_supply", "v_forward", "current_a"), []float64{vSupply, vForward, currentA}, lims(free, notNegative, positive)); err != nil {
		return LedResistorChoice{}, err
	}
	total := float64(ledsInSeries) * vForward
	if total >= vSupply {
		name := "v_forward"
		if ledsInSeries != 1 {
			name = "leds_in_series"
		}
		return LedResistorChoice{}, &Error{ErrNotPositive, name, "gives a forward voltage not below v_supply"}
	}
	ideal, err := LedResistor(vSupply, total, currentA)
	if err != nil {
		return LedResistorChoice{}, err
	}
	r, err := ESeriesAbove(ideal*(1-1e-12), series)
	if err != nil {
		return LedResistorChoice{}, err
	}
	drop := vSupply - total
	current := drop / r
	out := LedResistorChoice{ideal, r, current, drop * current, total * current, vSupply * current, total / vSupply}
	for _, x := range []float64{current, out.ResistorPowerW, out.LedPowerW, out.SupplyPowerW, out.Efficiency} {
		if _, err := result(x); err != nil {
			return LedResistorChoice{}, err
		}
	}
	return out, nil
}

// DividerChoice gives the two resistors in ohm, output in V, error in percent,
// current in A, powers in W and source resistance in ohm.
type DividerChoice struct {
	RTop, RBottom, RealVOut, ErrorPercent                  float64
	CurrentA, PowerTopW, PowerBottomW, SourceResistanceOhm float64
}

// DividerFromESeries selects a standard resistor pair for a wanted output voltage.
func DividerFromESeries(vIn, vOut float64, series string, totalMin, totalMax float64) (DividerChoice, error) {
	if err := check("v_in", vIn, positive); err != nil {
		return DividerChoice{}, err
	}
	if err := check("v_out", vOut, positive); err != nil {
		return DividerChoice{}, err
	}
	if vOut >= vIn {
		return DividerChoice{}, &Error{ErrNotPositive, "v_out", "must be below v_in"}
	}
	top, bottom, err := DividerBestPair(vOut/vIn, series, totalMin, totalMax)
	if err != nil {
		return DividerChoice{}, err
	}
	realOut, err := VoltageDivider(vIn, top, bottom)
	if err != nil {
		return DividerChoice{}, err
	}
	current := vIn / (top + bottom)
	pt, err := PowerFromCurrent(current, top)
	if err != nil {
		return DividerChoice{}, err
	}
	pb, err := PowerFromCurrent(current, bottom)
	if err != nil {
		return DividerChoice{}, err
	}
	source, err := Parallel([]float64{top, bottom})
	if err != nil {
		return DividerChoice{}, err
	}
	percent, err := result(100 * (realOut/vOut - 1))
	if err != nil {
		return DividerChoice{}, err
	}
	return DividerChoice{top, bottom, realOut, percent, current, pt, pb, source}, nil
}

// WireDrop gives conductor resistance in ohm, drop in V and percent, load
// voltage in V and conductor loss in W.
type WireDrop struct{ ResistanceOhm, DropV, DropPercent, LoadVoltageV, LossW float64 }

// WireVoltageDrop uses one-way length in metre and area in square millimetre.
// Resistivity is supplied by the caller in ohm metre; drop must be below vSupply.
func WireVoltageDrop(currentA, lengthM, areaMm2, resistivityOhmM, vSupply float64, circuit WireCircuit) (WireDrop, error) {
	f, err := wireDropForm(circuit)
	if err != nil {
		return WireDrop{}, err
	}
	v := []float64{currentA, lengthM, areaMm2, resistivityOhmM, vSupply}
	if err := checkAll(f.names, v, f.lims); err != nil {
		return WireDrop{}, err
	}
	out, err := f.core(v)
	if err != nil {
		return WireDrop{}, err
	}
	return WireDrop{out[0], out[1], out[2], out[3], out[4]}, nil
}
