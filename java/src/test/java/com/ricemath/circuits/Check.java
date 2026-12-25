package com.ricemath.circuits;

import java.nio.file.Files;
import java.nio.file.Path;

/** Helpers of the test programs. */
final class Check {
    private Check() { }

    static Path root() {
        Path p = Path.of("").toAbsolutePath();
        while (p != null && !Files.exists(p.resolve("capi/include/ricemath_circuits.h"))) {
            p = p.getParent();
        }
        if (p == null) {
            throw new IllegalStateException("run from inside the repository");
        }
        return p;
    }

    static void that(boolean ok, String what) {
        if (!ok) {
            throw new AssertionError(what);
        }
    }

    static void close(double got, double want, double tol, String what) {
        double scale = Math.max(Math.abs(want), Double.MIN_VALUE);
        that(Math.abs(got - want) <= tol * scale, what + ": got " + got + ", want " + want);
    }

    static String camel(String snake) {
        StringBuilder b = new StringBuilder();
        boolean up = false;
        for (char c : snake.toCharArray()) {
            if (c == '_') {
                up = true;
            } else {
                b.append(up ? Character.toUpperCase(c) : c);
                up = false;
            }
        }
        return b.toString();
    }
}
