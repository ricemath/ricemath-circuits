package circuits

import (
	"math"
	"testing"
)

// An overflow in a product must give the true value or an error, never 0.
func TestStdDevOverflowKeepsTrueValue(t *testing.T) {
	sd, err := stdDev([]float64{1e200, 1}, []float64{0, 1}, nil)
	if err != nil || sd != 1 {
		t.Fatalf("zero deviation: got %v, %v; want 1", sd, err)
	}
	corr := [][]float64{{1, -0.5}, {-0.5, 1}}
	sd, err = stdDev([]float64{1e200, 1e200}, []float64{1, 1}, corr)
	if err != nil || math.Abs(sd-1e200) > 1e190 {
		t.Fatalf("negative correlation: got %v, %v; want 1e200", sd, err)
	}
	sd, err = stdDev([]float64{2, 3}, []float64{0.5, 0.25}, nil)
	if err != nil || math.Abs(sd-math.Sqrt(1.5625)) > 1e-15 {
		t.Fatalf("ordinary: got %v, %v", sd, err)
	}
}
