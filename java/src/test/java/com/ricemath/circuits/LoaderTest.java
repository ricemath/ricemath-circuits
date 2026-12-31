package com.ricemath.circuits;

/** When no library can be loaded, the message names the property, the variable and the expected file. */
public final class LoaderTest {
    private LoaderTest() { }

    /**
     * Runs the test with the property set to a missing file.
     *
     * @param args "unsupported" checks a platform without a bundled resource
     */
    public static void main(String[] args) {
        Check.that(Native.platform("Darwin", "arm64").equals("macos-aarch64"), "Darwin mapping");
        Check.that(Native.platform("Windows 11", "amd64").equals("windows-x86_64"), "Windows mapping");
        Check.that(Native.platform("Linux", "aarch64").equals("linux-aarch64"), "Linux mapping");
        boolean unsupported = args.length > 0;
        if (unsupported) {
            System.clearProperty("ricemath.circuits.lib");
            System.setProperty("os.name", "unsupported");
            System.setProperty("os.arch", "unknown");
        } else {
            System.setProperty("ricemath.circuits.lib", "missing/ricemath_circuits_capi");
        }
        try {
            Circuits.rcCutoffHz(1.0, 1.0);
        } catch (CircuitsException error) {
            Check.that(error.kind() == CircuitsException.Kind.LIBRARY, "kind " + error.kind());
            String text = error.getMessage();
            Check.that(text.contains("ricemath.circuits.lib") && text.contains("RICEMATH_CIRCUITS_LIB")
                    && text.contains("ricemath_circuits_capi"), text);
            if (unsupported) {
                Check.that(text.contains("unsupported-unknown"), text);
            }
            System.out.println("LoaderTest ok: " + (unsupported ? "unsupported platform" : "override precedence"));
            return;
        }
        throw new AssertionError("the library loaded from a missing file");
    }
}
