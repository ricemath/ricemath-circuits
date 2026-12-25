package com.ricemath.circuits;

import java.nio.file.Files;
import java.util.Arrays;

/** Runs the example of java/README.md and compares its output with the page. */
public final class ExampleTest {
    private ExampleTest() { }

    /**
     * Runs the test.
     *
     * @param args not used
     * @throws Exception when the page cannot be read
     */
    public static void main(String[] args) throws Exception {
        String page = Files.readString(Check.root().resolve("java/README.md"));
        String expected = page.split("Output:\n\n```text\n", 2)[1].split("```", 2)[0];
        StringBuilder out = new StringBuilder();
        out.append(Circuits.rcCutoffHz(10000.0, 1e-8)).append('\n');
        out.append(Arrays.toString(Circuits.resistorColorCode(4700.0, 5.0, 4))).append('\n');
        out.append(Circuits.bandwidthHzU(new Measured(1000.0, 10.0), new Measured(5.0, 0.1))).append('\n');
        try {
            Circuits.rcCutoffHz(-1.0, 1e-8);
        } catch (CircuitsException error) {
            out.append(error.kind()).append(' ').append(error.argument()).append(' ').append(error.reason()).append('\n');
        }
        Check.that(out.toString().equals(expected), "the example output differs:\n" + out + "---\n" + expected);
        Check.that(page.contains("rcCutoffHz(10000.0, 1e-8)"), "the page shows the call");
        System.out.println("ExampleTest ok");
    }
}
