package circuits

import (
	"os"
	"regexp"
	"strings"
	"testing"
)

func readme(t *testing.T) string {
	b, err := os.ReadFile("README.md")
	if err != nil {
		t.Fatal(err)
	}
	return string(b)
}

// Each exported function appears on the page with its argument list.
func TestEveryGoFunctionIsOnThePage(t *testing.T) {
	page := readme(t)
	for name := range goFunctions(t, ".") {
		if !strings.Contains(page, "`"+name+"(") {
			t.Errorf("%s has no entry with arguments on README.md", name)
		}
	}
}

// The page has the five sections.
func TestPageHeadings(t *testing.T) {
	page := readme(t)
	for _, h := range []string{"## Install", "## Example", "## Errors", "## Functions", "## Release notes"} {
		if !regexp.MustCompile("(?m)^" + h + "$").MatchString(page) {
			t.Errorf("missing heading %q", h)
		}
	}
}

// The page has no text about the work on the repository.
func TestPageHasNoWorkText(t *testing.T) {
	page := strings.ToLower(readme(t))
	for _, w := range []string{"task", "milestone", "gate", "worktree", "commit", "agents.md", "plan.md", "reviewer"} {
		if regexp.MustCompile(`\b` + regexp.QuoteMeta(w) + `\b`).MatchString(page) {
			t.Errorf("README.md contains %q", w)
		}
	}
}

// The output on the page equals the Output comment of Example in example_test.go.
func TestPageOutputMatchesExample(t *testing.T) {
	page := readme(t)
	i := strings.Index(page, "Output:\n\n```\n")
	if i < 0 {
		t.Fatal("no output block on README.md")
	}
	rest := page[i+len("Output:\n\n```\n"):]
	shown := rest[:strings.Index(rest, "```")]

	src, err := os.ReadFile("example_test.go")
	if err != nil {
		t.Fatal(err)
	}
	s := string(src)
	j := strings.Index(s, "// Output:\n")
	var want strings.Builder
	for _, l := range strings.Split(s[j+len("// Output:\n"):], "\n") {
		if l == "}" {
			break
		}
		want.WriteString(strings.TrimPrefix(strings.TrimSpace(l), "// ") + "\n")
	}
	if shown != want.String() {
		t.Errorf("page output %q, example output %q", shown, want.String())
	}
}
