package com.ricemath.circuits;

import java.lang.reflect.Method;
import java.lang.reflect.Modifier;
import java.lang.reflect.RecordComponent;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.OptionalDouble;

/** Replays the fixtures of tests/data (written by the generators of tools/oracle) at 1e-12. */
public final class ReplayTest {
    private static final double TOLERANCE = 1e-12;

    private ReplayTest() { }

    private static double[] nums(String text) {
        String[] parts = text.trim().split("\\s+");
        double[] out = new double[parts.length];
        for (int i = 0; i < parts.length; i++) {
            out[i] = Double.parseDouble(parts[i]);
        }
        return out;
    }

    private static void flat(Object value, List<Double> out) throws ReflectiveOperationException {
        if (value instanceof Double d) {
            out.add(d);
        } else if (value instanceof Number n) {
            out.add(n.doubleValue());
        } else if (value instanceof double[] a) {
            for (double d : a) {
                out.add(d);
            }
        } else if (value instanceof Object[] a) {
            for (Object o : a) {
                flat(o, out);
            }
        } else if (value instanceof OptionalDouble o) {
            if (o.isPresent()) {
                out.add(o.getAsDouble());
            }
        } else if (value != null && value.getClass().isRecord()) {
            for (RecordComponent c : value.getClass().getRecordComponents()) {
                flat(c.getAccessor().invoke(value), out);
            }
        }
    }

    private static Object convert(double v, Class<?> type) {
        if (type == double.class) {
            return v;
        } else if (type == int.class) {
            return (int) v;
        } else if (type == long.class) {
            return (long) v;
        }
        return null;
    }

    private static Method find(String name, int arity) {
        for (Method m : Circuits.class.getDeclaredMethods()) {
            if (Modifier.isPublic(m.getModifiers()) && m.getName().equals(name) && m.getParameterCount() == arity) {
                return m;
            }
        }
        return null;
    }

    /**
     * Runs the test.
     *
     * @param args optional folder containing the generated TSV fixtures
     * @throws Exception when a file cannot be read or a call fails
     */
    public static void main(String[] args) throws Exception {
        int replayed = 0;
        int other = 0;
        try (var files = Files.list(args.length == 0 ? Check.root().resolve("tests/data") : Path.of(args[0]))) {
            for (Path file : files.filter(p -> p.toString().endsWith(".tsv")).sorted().toList()) {
                for (String line : Files.readAllLines(file)) {
                    if (line.isEmpty() || line.startsWith("#")) {
                        continue;
                    }
                    String[] f = line.split("\t");
                    switch (f[0]) {
                        case "fn" -> {
                            double[] in = nums(f[2]);
                            Method m = find(Check.camel(f[1]), in.length);
                            if (m == null) {
                                continue;
                            }
                            Object[] call = new Object[in.length];
                            boolean numeric = true;
                            for (int i = 0; i < in.length; i++) {
                                call[i] = convert(in[i], m.getParameterTypes()[i]);
                                numeric &= call[i] != null;
                            }
                            if (!numeric) {
                                continue;
                            }
                            List<Double> got = new ArrayList<>();
                            flat(m.invoke(null, call), got);
                            double[] want = nums(f[3]);
                            Check.that(got.size() == want.length, f[1] + ": output count " + got.size() + " and " + want.length);
                            for (int i = 0; i < want.length; i++) {
                                Check.close(got.get(i), want[i], TOLERANCE, f[1] + " output " + i);
                            }
                            replayed++;
                        }
                        case "exact" -> {
                            String[] parts = f[1].trim().split("\\s+");
                            long[] values = new long[parts.length];
                            for (int i = 0; i < parts.length; i++) {
                                values[i] = Long.parseUnsignedLong(parts[i]);
                            }
                            Fraction r = Circuits.parallelExact(values);
                            Check.that(Long.toUnsignedString(r.numerator()).equals(f[2])
                                    && Long.toUnsignedString(r.denominator()).equals(f[3]), "exact " + f[1]);
                            other++;
                        }
                        case "slice" -> {
                            if (f[1].equals("series") || f[1].equals("parallel")) {
                                double got = f[1].equals("series") ? Circuits.series(nums(f[2])) : Circuits.parallel(nums(f[2]));
                                Check.close(got, Double.parseDouble(f[3]), TOLERANCE, "slice " + f[1]);
                                other++;
                            }
                        }
                        case "divider" -> {
                            PartPair p = Circuits.dividerBestPair(Double.parseDouble(f[2]), ESeries.valueOf(f[1]),
                                    Double.parseDouble(f[3]), Double.parseDouble(f[4]));
                            Check.that(p.first() == Double.parseDouble(f[5]) && p.second() == Double.parseDouble(f[6]),
                                    "divider " + f[1] + " " + f[2]);
                            other++;
                        }
                        case "pair" -> {
                            if (f[3].equals("single") || f[3].equals("series") || f[3].equals("parallel")) {
                                ResistorPair p = Circuits.resistorBestPair(Double.parseDouble(f[2]), ESeries.valueOf(f[1]));
                                Check.that(p.kind().name().equalsIgnoreCase(f[3]), "pair kind " + f[2]);
                                other++;
                            }
                        }
                        default -> { }
                    }
                }
            }
        }
        Check.that(replayed >= 100, "only " + replayed + " fixture rows replayed");
        Check.that(other >= 50, "only " + other + " other fixture rows replayed");
        System.out.println("ReplayTest ok: " + replayed + " fn rows, " + other + " other rows");
    }
}
