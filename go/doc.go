// Package circuits calculates everyday electronics formulas: Ohm's law, series and parallel
// networks, voltage dividers, reactance, filters, resonance, LED timers, decibels and wire gauges.
//
// Each function returns a value and an error. The error names the argument and the rule that it
// broke. For example, this prints the voltage across a 470 ohm resistor carrying 20 milliamperes:
//
//	v, err := circuits.OhmsLawVoltage(0.02, 470)
//	if err != nil {
//		panic(err)
//	}
//	fmt.Printf("%.1f V\n", v)
//
// The functions are listed, with their argument lists, in the README at
// https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md and in the package index.
package circuits
