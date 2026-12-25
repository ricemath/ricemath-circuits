package circuits_test

import (
	"errors"
	"fmt"

	circuits "github.com/ricemath/ricemath-circuits/go"
)

// Example runs the same code as the example on README.md.
func Example() {
	v, err := circuits.VoltageDivider(5, 10000, 10000)
	fmt.Println(v, err)

	_, err = circuits.OhmsLawCurrent(5, 0)
	var ce *circuits.Error
	if errors.As(err, &ce) {
		fmt.Println(ce.Kind, ce.Arg)
	}
	fmt.Println(errors.Is(err, circuits.ErrNotPositive))
	// Output:
	// 2.5 <nil>
	// not positive resistance
	// true
}
