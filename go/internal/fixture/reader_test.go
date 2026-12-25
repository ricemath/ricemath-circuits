package fixture

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// A malformed fixture gives an error that names the file, and no panic.
func TestMalformedFixtureNamesFile(t *testing.T) {
	bad := map[string]string{
		"short.tsv":   "fn\tseries\t1 2\n",
		"letters.tsv": "fn\tseries\t1 x\t3\t4\n",
	}
	for name, text := range bad {
		p := filepath.Join(t.TempDir(), name)
		if err := os.WriteFile(p, []byte(text), 0o600); err != nil {
			t.Fatal(err)
		}
		_, err := Read(p)
		if err == nil || !strings.Contains(err.Error(), name) {
			t.Errorf("%s: error %v does not name the file", name, err)
		}
	}
	if _, err := Read(filepath.Join(t.TempDir(), "absent.tsv")); err == nil || !strings.Contains(err.Error(), "absent.tsv") {
		t.Errorf("missing file: error %v", err)
	}
}
