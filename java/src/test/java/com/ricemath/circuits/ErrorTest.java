package com.ricemath.circuits;

/** Rejected input gives a CircuitsException with the kind and the fields; the process goes on. */
public final class ErrorTest {
    private ErrorTest() { }

    private static CircuitsException caught(Runnable call) {
        try {
            call.run();
        } catch (CircuitsException error) {
            return error;
        }
        throw new AssertionError("no exception");
    }

    /**
     * Runs the test.
     *
     * @param args not used
     */
    public static void main(String[] args) {
        CircuitsException e = caught(() -> Circuits.rcCutoffHz(-1.0, 1e-7));
        Check.that(e.kind() == CircuitsException.Kind.INVALID && e.argument().equals("r") && !e.reason().isEmpty(),
                "rc_cutoff_hz: " + e);
        e = caught(() -> Circuits.parallel(new double[0]));
        Check.that(e.kind() != null, "empty slice: " + e);
        e = caught(() -> Circuits.resistorColorCode(4700.0, 5.0, 9));
        Check.that(e.argument().equals("bands"), "bands: " + e);
        e = caught(() -> Circuits.adcVoltage(1L << 40, 5.0, 8));
        Check.that(e.kind() == CircuitsException.Kind.OVERFLOW && e.argument().equals("code"), "overflow: " + e);
        e = caught(() -> Circuits.parallelExact(new long[] {0, 1}));
        Check.that(e.kind() != null, "zero: " + e);
        e = caught(() -> Circuits.series(new double[] {1.0, Double.NaN}));
        Check.that(e.kind() == CircuitsException.Kind.INVALID, "nan: " + e);
        e = caught(() -> Circuits.rcCutoffHzPropagate(new double[] {1.0}, new double[] {0.1}, null));
        Check.that(e.kind() == CircuitsException.Kind.LENGTH, "length: " + e);
        e = caught(() -> Circuits.series(null));
        Check.that(e.kind() == CircuitsException.Kind.NULL && e.argument().equals("values"), "null: " + e);
        // after all these errors the library still works
        Check.close(Circuits.rcCutoffHz(10000.0, 1e-8), 1591.5494309189535, 1e-12, "after errors");
        Check.that(Circuits.resistorColorCode(4700.0, 5.0, 4)[0] == Color.YELLOW, "colours");
        Check.that(Circuits.eSeriesValues(ESeries.E3).length == 3, "e3 values");
        System.out.println("ErrorTest ok");
    }
}
