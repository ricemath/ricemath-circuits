package com.ricemath.circuits;

/** When no library can be loaded, the message names the property, the variable and the expected file. */
public final class LoaderTest {
    private LoaderTest() { }

    /**
     * Runs the test with the property set to a missing file.
     *
     * @param args not used
     */
    public static void main(String[] args) {
        System.setProperty("ricemath.circuits.lib", "/no/such/folder/libricemath_circuits_capi.so");
        try {
            Circuits.rcCutoffHz(1.0, 1.0);
        } catch (CircuitsException error) {
            Check.that(error.kind() == CircuitsException.Kind.LIBRARY, "kind " + error.kind());
            String text = error.getMessage();
            Check.that(text.contains("ricemath.circuits.lib") && text.contains("RICEMATH_CIRCUITS_LIB")
                    && text.contains("ricemath_circuits_capi"), text);
            System.out.println("LoaderTest ok");
            return;
        }
        throw new AssertionError("the library loaded from a missing file");
    }
}
