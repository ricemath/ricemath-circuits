package circuits

import (
	"go/ast"
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
	"testing"
)

func camel(s string) string {
	p := strings.Split(s, "_")
	for i, w := range p {
		p[i] = strings.ToUpper(w[:1]) + w[1:]
	}
	return strings.Join(p, "")
}

// rustFunctions lists the public functions of the C header by their full names, with the
// _u and _propagate endings kept. The _batch forms are left out. A name whose plain form has no
// spec file (as `identity`) is not a library function.
func rustFunctions(t *testing.T) []string {
	files, err := filepath.Glob(filepath.Join("..", "spec", "functions", "*.yaml"))
	if err != nil || len(files) == 0 {
		t.Fatalf("no spec files: %v", err)
	}
	plain := map[string]bool{}
	for _, f := range files {
		plain[strings.TrimSuffix(filepath.Base(f), ".yaml")] = true
	}
	header, err := os.ReadFile(filepath.Join("..", "capi", "include", "ricemath_circuits.h"))
	if err != nil {
		t.Fatal(err)
	}
	var names []string
	for _, m := range regexp.MustCompile(`rm_circuits_([a-z0-9_]+)\(`).FindAllStringSubmatch(string(header), -1) {
		n := m[1]
		base := strings.TrimSuffix(strings.TrimSuffix(n, "_propagate"), "_u")
		if !strings.HasSuffix(n, "_batch") && plain[base] {
			names = append(names, n)
		}
	}
	if len(names) < len(plain) {
		t.Fatalf("header has %d names for %d spec files", len(names), len(plain))
	}
	return names
}

// goFunctions lists the exported functions of the package files in dir.
func goFunctions(t *testing.T, dir string) map[string]bool {
	files, _ := filepath.Glob(filepath.Join(dir, "*.go"))
	have := map[string]bool{}
	for _, f := range files {
		if strings.HasSuffix(f, "_test.go") {
			continue
		}
		tree, err := parser.ParseFile(token.NewFileSet(), f, nil, 0)
		if err != nil {
			t.Fatal(err)
		}
		for _, d := range tree.Decls {
			if fd, ok := d.(*ast.FuncDecl); ok && fd.Recv == nil && fd.Name.IsExported() {
				have[fd.Name.Name] = true
			}
		}
	}
	return have
}

var reason = regexp.MustCompile("(?m)^- `([a-z0-9_]+)`: \\S")

// missing returns the Rust functions with neither a Go function nor a reason in readme.
func missing(rust []string, have map[string]bool, readme string) []string {
	why := map[string]bool{}
	for _, m := range reason.FindAllStringSubmatch(readme, -1) {
		if m[1] == "divider_from_e_series" || m[1] == "led_resistor_from_e_series" || m[1] == "wire_voltage_drop" {
			why[m[1]] = true
		}
	}
	var out []string
	for _, n := range rust {
		if !have[camel(n)] && !why[n] {
			out = append(out, n)
		}
	}
	sort.Strings(out)
	return out
}

// Every Rust public function has a Go function or a named reason on go/README.md.
func TestEveryRustFunctionIsCovered(t *testing.T) {
	readme, err := os.ReadFile("README.md")
	if err != nil {
		t.Fatal(err)
	}
	if m := missing(rustFunctions(t), goFunctions(t, "."), string(readme)); len(m) > 0 {
		t.Errorf("Rust functions with no Go function and no reason on go/README.md: %v", m)
	}
}

// Given the Go page, reading it must find no pending-port marker.
func TestPageHasNoPendingPorts(t *testing.T) {
	readme, err := os.ReadFile("README.md")
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(string(readme), "not ported yet") {
		t.Error("Go page still lists functions as not ported yet")
	}
}

// A Go package that lacks a Rust function makes the check fail and name it.
func TestMissingFunctionIsNamed(t *testing.T) {
	have := map[string]bool{"Series": true}
	got := missing([]string{"series", "parallel"}, have, "- `other`: reason\n")
	if len(got) != 1 || got[0] != "parallel" {
		t.Errorf("got %v, want [parallel]", got)
	}
	if got := missing([]string{"parallel"}, have, "- `parallel`: not ported yet\n"); len(got) != 1 {
		t.Errorf("an arbitrary named reason must not hide a missing function: %v", got)
	}
}

// The three record omissions require a reason; all other omissions fail even
// when the page supplies a reason.
func TestOnlyThreeRecordOmissionsAreAllowed(t *testing.T) {
	for _, name := range []string{"divider_from_e_series", "led_resistor_from_e_series", "wire_voltage_drop"} {
		if got := missing([]string{name}, nil, "- `"+name+"`: record result\n"); len(got) != 0 {
			t.Errorf("documented record omission rejected: %v", got)
		}
		if got := missing([]string{name}, nil, ""); len(got) != 1 {
			t.Errorf("undocumented record omission accepted: %s", name)
		}
	}
}

// A function that the package has is not named on the page as missing, and a listed name is a header name.
func TestPageListsOnlyMissingFunctions(t *testing.T) {
	readme, err := os.ReadFile("README.md")
	if err != nil {
		t.Fatal(err)
	}
	have, rust := goFunctions(t, "."), map[string]bool{}
	for _, n := range rustFunctions(t) {
		rust[n] = true
	}
	for _, m := range reason.FindAllStringSubmatch(string(readme), -1) {
		if have[camel(m[1])] {
			t.Errorf("%s is in the package but the page lists it as missing", m[1])
		}
		if !rust[m[1]] && !strings.Contains(m[0], "(") {
			t.Errorf("%s is listed on the page but is not in the C header", m[1])
		}
	}
}

// The functions of this row, with their _u and _propagate forms, are in the package.
func TestRowFunctionsArePresent(t *testing.T) {
	have := goFunctions(t, ".")
	for _, n := range []string{"parallel_exact", "voltage_divider_loaded", "wheatstone_voltage", "wheatstone_unknown",
		"delta_to_wye", "wye_to_delta", "impedance_rlc_series", "impedance_rlc_parallel", "rc_time_to_voltage",
		"quality_factor_parallel", "tolerance"} {
		if !have[camel(n)] {
			t.Errorf("missing %s", n)
		}
		if n == "parallel_exact" || n == "tolerance" {
			continue
		}
		for _, e := range []string{"_u", "_propagate"} {
			if !have[camel(n+e)] {
				t.Errorf("missing %s", n+e)
			}
		}
	}
}

// The series, pair, colour and mark functions, with their _u and _propagate forms that the header has, are in the package.
func TestSeriesColorMarkFunctionsArePresent(t *testing.T) {
	have, header := goFunctions(t, "."), map[string]bool{}
	for _, n := range rustFunctions(t) {
		header[n] = true
	}
	for _, n := range []string{"e_series_values", "e_series_below", "e_series_above", "nearest_e_series",
		"is_e_series", "series_tolerance_percent", "divider_best_pair", "resistor_best_pair",
		"resistor_from_colors", "resistor_color_code", "resistor_from_mark", "capacitor_from_mark"} {
		for _, e := range []string{"", "_u", "_propagate"} {
			if header[n+e] && !have[camel(n+e)] {
				t.Errorf("missing %s", n+e)
			}
		}
		if !header[n] || !have[camel(n)] {
			t.Errorf("%s is not in the header or the package", n)
		}
	}
}

// The functions of this row (LED, timer, amplifier, decibel, converter, battery and wire), with their
// _u and _propagate forms, are in the package; a missing one fails here.
func TestLedTimerWireRowFunctionsArePresent(t *testing.T) {
	have := goFunctions(t, ".")
	plain := []string{"led_resistor", "led_resistor_power_w", "timer_555_astable", "timer_555_monostable",
		"opamp_gain_inverting", "opamp_gain_noninverting", "opamp_output_difference", "opamp_bandwidth_hz",
		"db_from_power_ratio", "db_from_amplitude_ratio", "power_ratio_from_db", "amplitude_ratio_from_db",
		"dbm_from_watt", "watt_from_dbm", "adc_voltage", "battery_life_h", "awg_from_diameter_mm", "wire_resistance"}
	for _, n := range plain {
		for _, e := range []string{"", "_u", "_propagate"} {
			if !have[camel(n+e)] {
				t.Errorf("missing %s", n+e)
			}
		}
	}
	for _, n := range []string{"timer_555_parts", "adc_code", "awg_diameter_mm", "awg_area_mm2"} {
		if !have[camel(n)] {
			t.Errorf("missing %s", n)
		}
	}
}

// Given the completed port, the page has no deferred uncertainty forms.
func TestPageHasNoDeferredForms(t *testing.T) {
	page, err := os.ReadFile("README.md")
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(string(page), "not ported yet") {
		t.Fatal("page still defers uncertainty forms")
	}
}
