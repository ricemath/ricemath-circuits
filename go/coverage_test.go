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

// rustFunctions lists the public functions of the Rust crate by their spec files.
func rustFunctions(t *testing.T) []string {
	files, err := filepath.Glob(filepath.Join("..", "spec", "functions", "*.yaml"))
	if err != nil || len(files) == 0 {
		t.Fatalf("no spec files: %v", err)
	}
	var names []string
	for _, f := range files {
		names = append(names, strings.TrimSuffix(filepath.Base(f), ".yaml"))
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
		why[m[1]] = true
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

// A Go package that lacks a Rust function makes the check fail and name it.
func TestMissingFunctionIsNamed(t *testing.T) {
	have := map[string]bool{"Series": true}
	got := missing([]string{"series", "parallel"}, have, "- `other`: reason\n")
	if len(got) != 1 || got[0] != "parallel" {
		t.Errorf("got %v, want [parallel]", got)
	}
	if got := missing([]string{"parallel"}, have, "- `parallel`: not ported yet\n"); len(got) != 0 {
		t.Errorf("a named reason must pass: %v", got)
	}
}
