package circuits

import (
	"math"
	"testing"
)

// Given generated whole-circuit fixtures, each plain record replays every field.
func TestWholeTaskReplay(t *testing.T) {
	series := []string{"E3", "E6", "E12", "E24", "E48", "E96", "E192"}
	for _, kind := range []string{"led", "divider_e", "wire"} {
		data := rows(t, "whole_task.tsv", kind)
		if len(data) == 0 {
			t.Fatalf("no %s rows", kind)
		}
		for _, row := range data {
			v, code, want := floats(t, row[0]), int(floats(t, row[1])[0]), floats(t, row[2])
			var got []float64
			switch kind {
			case "led":
				c, err := LedResistorFromESeries(v[0], v[1], v[2], uint32(v[3]), series[code])
				if err != nil {
					t.Fatal(err)
				}
				got = []float64{c.ExactOhm, c.ResistorOhm, c.RealCurrentA, c.ResistorPowerW, c.LedPowerW, c.SupplyPowerW, c.Efficiency}
			case "divider_e":
				c, err := DividerFromESeries(v[0], v[1], series[code], v[2], v[3])
				if err != nil {
					t.Fatal(err)
				}
				got = []float64{c.RTop, c.RBottom, c.RealVOut, c.ErrorPercent, c.CurrentA, c.PowerTopW, c.PowerBottomW, c.SourceResistanceOhm}
			case "wire":
				c, err := WireVoltageDrop(v[0], v[1], v[2], v[3], v[4], WireCircuit(code))
				if err != nil {
					t.Fatal(err)
				}
				got = []float64{c.ResistanceOhm, c.DropV, c.DropPercent, c.LoadVoltageV, c.LossW}
			}
			for i, x := range got {
				requireRelative(t, x, want[i], 1e-9)
			}
		}
	}
}

// Given valid fixture inputs, invalid boundaries and non-finite inputs return errors.
func TestWholeTaskRejectsInvalidInputs(t *testing.T) {
	led := floats(t, rows(t, "whole_task.tsv", "led")[0][0])
	for _, n := range []uint32{0, 1001} {
		if _, err := LedResistorFromESeries(led[0], led[1], led[2], n, "E12"); err == nil {
			t.Fatal("LED count accepted")
		}
	}
	for _, x := range []float64{math.NaN(), math.Inf(1), -1} {
		if _, err := DividerFromESeries(x, led[1], "E12", 1, 2); err == nil {
			t.Fatal("bad supply accepted")
		}
		if _, err := LedResistorFromESeries(led[0], x, led[2], 1, "E12"); err == nil {
			t.Fatal("bad forward voltage accepted")
		}
	}
	if _, err := DividerFromESeries(led[0], led[0], "E12", 1, 2); err == nil {
		t.Fatal("output at supply accepted")
	}
	wire := floats(t, rows(t, "whole_task.tsv", "wire")[0][0])
	for _, c := range []WireCircuit{TwoWire, ThreePhase} {
		w, err := WireVoltageDrop(0, wire[1], wire[2], wire[3], wire[4], c)
		if err != nil || w.DropV != 0 || w.LossW != 0 {
			t.Fatalf("zero current: %v %v", w, err)
		}
		if _, err := WireVoltageDrop(wire[0], wire[1], 0, wire[3], wire[4], c); err == nil {
			t.Fatal("zero area accepted")
		}
		if _, err := WireVoltageDrop(wire[0], wire[1], wire[2], wire[3], math.SmallestNonzeroFloat64, c); err == nil {
			t.Fatal("excessive drop accepted")
		}
	}
	if _, err := WireVoltageDrop(wire[0], wire[1], wire[2], wire[3], wire[4], WireCircuit(-1)); err == nil {
		t.Fatal("bad circuit accepted")
	}
}
