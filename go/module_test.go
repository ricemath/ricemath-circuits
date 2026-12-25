package circuits

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestModuleFile(t *testing.T) {
	b, err := os.ReadFile("go.mod")
	if err != nil {
		t.Fatal(err)
	}
	s := string(b)
	if !strings.Contains(s, "module github.com/ricemath/ricemath-circuits/go\n") || !strings.Contains(s, "\ngo 1.24\n") {
		t.Fatalf("bad go.mod:\n%s", s)
	}
	if strings.Contains(s, "require") {
		t.Fatal("go.mod must have no dependency")
	}
}

func TestNoCgo(t *testing.T) {
	files, _ := filepath.Glob("*.go")
	for _, f := range files {
		b, _ := os.ReadFile(f)
		if strings.Contains(string(b), "import \"C\"") && f != "module_test.go" {
			t.Errorf("%s uses cgo", f)
		}
	}
}
