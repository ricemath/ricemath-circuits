// Package fixture reads the generated test tables of tests/data.
package fixture

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

// Row is one data line: its kind (the first field) and its other tab-separated fields.
type Row struct {
	Kind   string
	Fields []string
	Line   int
}

// Floats parses a space-separated list of numbers.
func Floats(s string) ([]float64, error) {
	out := []float64{}
	for _, w := range strings.Fields(s) {
		x, err := strconv.ParseFloat(w, 64)
		if err != nil {
			return nil, err
		}
		out = append(out, x)
	}
	return out, nil
}

// Read returns the rows of a fixture file. A row of kind fn needs 5 fields and a row
// of kind slice needs 5 fields; each number list must parse. An error names the file.
func Read(path string) ([]Row, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("fixture %s: %w", path, err)
	}
	var rows []Row
	for i, line := range strings.Split(string(data), "\n") {
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		f := strings.Split(line, "\t")
		if (f[0] == "fn" || f[0] == "slice") && len(f) != 5 {
			return nil, fmt.Errorf("fixture %s line %d: %d fields, want 5", path, i+1, len(f))
		}
		if f[0] == "fn" || f[0] == "slice" {
			for _, k := range []int{2, 3, 4} {
				if _, err := Floats(f[k]); err != nil {
					return nil, fmt.Errorf("fixture %s line %d: %w", path, i+1, err)
				}
			}
		}
		rows = append(rows, Row{Kind: f[0], Fields: f[1:], Line: i + 1})
	}
	return rows, nil
}
