package circuits

import "math"

// Color is a colour of the resistor colour code: an index into ColorTable, which is
// spec/color_codes.tsv. Black to White are the digits 0 to 9.
type Color int

// The colours, in the order of the C interface.
const (
	Black Color = iota
	Brown
	Red
	Orange
	Yellow
	Green
	Blue
	Violet
	Grey
	White
	Gold
	Silver
	None
)

// Name gives the colour name of the table, or "" for a number that is no colour.
func (c Color) Name() string {
	if c < 0 || int(c) >= len(ColorTable) {
		return ""
	}
	return ColorTable[c].Name
}

func (c Color) known() bool { return c >= 0 && int(c) < len(ColorTable) }

func (c Color) digit() (int, bool) {
	if c >= Black && c <= White {
		return ColorTable[c].Digit, true
	}
	return 0, false
}

// multiplierExp is the exponent of the multiplier band; a colour without one gives false.
func (c Color) multiplierExp() (int, bool) {
	if !c.known() || math.IsNaN(ColorTable[c].MultiplierExp) {
		return 0, false
	}
	return int(ColorTable[c].MultiplierExp), true
}

// ResistorColors is the result of ResistorFromColors.
type ResistorColors struct {
	Value            float64 // ohm
	TolerancePercent float64
	HasTempCoeff     bool
	TempCoeffPpm     float64 // ppm per kelvin, when HasTempCoeff
}

// scaledInt is n * 10^exp with one rounding (src/color.rs scaled).
func scaledInt(n, exp int) float64 {
	if exp >= 0 {
		return float64(n) * pow10(exp)
	}
	return float64(n) / pow10(-exp)
}

// ResistorFromColors reads the bands of a 3, 4, 5 or 6 band resistor (digits, multiplier,
// optional tolerance, optional temperature coefficient). A missing tolerance is 20 percent. The
// error has Arg "bands"; kind ErrNoValue for a temperature band that the table has no value for.
func ResistorFromColors(bands []Color) (ResistorColors, error) {
	var nDigits int
	switch len(bands) {
	case 3, 4:
		nDigits = 2
	case 5, 6:
		nDigits = 3
	default:
		return ResistorColors{}, &Error{ErrInvalid, "bands", "must have 3, 4, 5 or 6 colours"}
	}
	n := 0
	for _, c := range bands[:nDigits] {
		d, ok := c.digit()
		if !ok {
			return ResistorColors{}, &Error{ErrInvalid, "bands", "has a digit band that is not black to white"}
		}
		n = n*10 + d
	}
	exp, ok := bands[nDigits].multiplierExp()
	if !ok {
		return ResistorColors{}, &Error{ErrInvalid, "bands",
			"has a multiplier band that is not a digit colour, gold or silver"}
	}
	out := ResistorColors{TolerancePercent: 20}
	if len(bands) > nDigits+1 {
		c := bands[nDigits+1]
		if !c.known() || math.IsNaN(ColorTable[c].TolerancePercent) {
			return ResistorColors{}, &Error{ErrInvalid, "bands", "has a tolerance band that is not a tolerance colour"}
		}
		out.TolerancePercent = ColorTable[c].TolerancePercent
	}
	if len(bands) > nDigits+2 {
		c := bands[nDigits+2]
		switch {
		case c.known() && !math.IsNaN(ColorTable[c].TempCoeffPpm):
			out.HasTempCoeff, out.TempCoeffPpm = true, ColorTable[c].TempCoeffPpm
		case c == Black || c == Green || c == Blue || c == Violet || c == Grey:
			return ResistorColors{}, &Error{ErrNoValue, "bands", "has a temperature band with no value in the table"}
		default:
			return ResistorColors{}, &Error{ErrInvalid, "bands",
				"has a temperature band that is not a temperature colour"}
		}
	}
	out.Value = scaledInt(n, exp)
	return out, nil
}

const (
	minColorValue = 1.0 / 10
	maxColorValue = 1e12
)

// toleranceOrder is the order in which ResistorColorCode looks for a tolerance colour.
var toleranceOrder = []Color{Gold, Silver, None, Brown, Red, Green, Blue, Violet}

// ResistorColorCode gives the 3, 4 or 5 bands of a resistor of exactly value (ohm, from 0.1 to
// 1e12) and tolerancePercent (0.1, 0.25, 0.5, 1, 2, 5, 10 or 20; 20 for 3 bands). The error has
// Arg "bands", "value" or "tolerance_percent".
func ResistorColorCode(value, tolerancePercent float64, bands int) ([]Color, error) {
	var nDigits int
	switch bands {
	case 3, 4:
		nDigits = 2
	case 5:
		nDigits = 3
	default:
		return nil, &Error{ErrInvalid, "bands", "must be 3, 4 or 5"}
	}
	if math.IsNaN(value) || math.IsInf(value, 0) {
		return nil, &Error{ErrNotFinite, "value", "must be finite"}
	}
	if value < minColorValue || value > maxColorValue {
		return nil, &Error{ErrOutOfRange, "value", "must be from 0.1 to 1e12"}
	}
	tol, found := None, false
	for _, c := range toleranceOrder {
		if t := ColorTable[c].TolerancePercent; math.Float64bits(t) == math.Float64bits(tolerancePercent) {
			tol, found = c, true
			break
		}
	}
	if !found {
		return nil, &Error{ErrInvalid, "tolerance_percent", "must be 0.1, 0.25, 0.5, 1, 2, 5, 10 or 20"}
	}
	if bands == 3 && tol != None {
		return nil, &Error{ErrInvalid, "tolerance_percent", "must be 20 for 3 bands"}
	}
	low := 10
	if nDigits == 3 {
		low = 100
	}
	high := low * 10
	for exp := -2; exp <= 9; exp++ {
		var d float64
		if exp >= 0 {
			d = math.Round(value / pow10(exp))
		} else {
			d = math.Round(value * pow10(-exp))
		}
		if d < float64(low) || d >= float64(high) {
			continue
		}
		digits := int(d)
		if math.Float64bits(scaledInt(digits, exp)) != math.Float64bits(value) {
			continue
		}
		out := make([]Color, bands)
		rest := digits
		for k := nDigits - 1; k >= 0; k-- {
			out[k] = Color(rest % 10)
			rest /= 10
		}
		switch exp {
		case -1:
			out[nDigits] = Gold
		case -2:
			out[nDigits] = Silver
		default:
			out[nDigits] = Color(exp)
		}
		if bands > 3 {
			out[nDigits+1] = tol
		}
		return out, nil
	}
	return nil, &Error{ErrInvalid, "value", "is not exactly digits times a multiplier for this number of bands"}
}

// colorStep is the shared work of the _u and _propagate forms: the colours are the same at
// value minus and plus 2 standard deviations, or the standard deviation is unavailable.
func colorStep(value, sd, tolerancePercent float64, bands int) (Propagated, []Color, error) {
	if math.IsNaN(sd) || math.IsInf(sd, 0) || sd < 0 {
		return Propagated{}, nil, &Error{ErrBadStdDev, "value", "std_dev is negative, infinite or NaN"}
	}
	colors, err := ResistorColorCode(value, tolerancePercent, bands)
	if err != nil {
		return Propagated{}, nil, err
	}
	var warning *Warning
	if sd > 0 {
		lo, hi := value-2*sd, value+2*sd
		if lo < minColorValue || hi > maxColorValue {
			warning = &Warning{seriesNearLimit, "value"}
		}
		a, errA := ResistorColorCode(math.Max(lo, minColorValue), tolerancePercent, bands)
		b, errB := ResistorColorCode(math.Min(hi, maxColorValue), tolerancePercent, bands)
		if errA != nil || errB != nil || !sameColors(a, b) {
			return Propagated{}, nil, &Error{ErrUnavailable, "value",
				"is within 2 standard deviations of a change of the colours"}
		}
	}
	return Propagated{Uncertain{value, 0, warning}, []float64{0}}, colors, nil
}

func sameColors(a, b []Color) bool {
	if len(a) != len(b) {
		return false
	}
	for i := range a {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}

// ResistorColorCodeU is ResistorColorCode for a measured value; it also gives the colours. The
// derivative is 0 except where the colours change.
func ResistorColorCodeU(value Measured, tolerancePercent float64, bands int) (Uncertain, []Color, error) {
	p, colors, err := colorStep(value.Value, value.StdDev, tolerancePercent, bands)
	return p.Output, colors, err
}

// ResistorColorCodePropagate is the _propagate form with the correlation check; it also gives the colours.
func ResistorColorCodePropagate(values, stdDevs []float64, correlation [][]float64,
	tolerancePercent float64, bands int) (Propagated, []Color, error) {
	if err := checkProp([]string{"value"}, stdDevs, correlation); err != nil {
		return Propagated{}, nil, err
	}
	if len(values) != 1 {
		return Propagated{}, nil, &Error{ErrEmpty, "values", "must have one entry for each input"}
	}
	return colorStep(values[0], stdDevs[0], tolerancePercent, bands)
}
