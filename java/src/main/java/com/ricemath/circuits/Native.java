package com.ricemath.circuits;

import java.io.IOException;
import java.io.InputStream;
import java.lang.foreign.Arena;
import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.MemoryLayout;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.SymbolLookup;
import java.lang.foreign.ValueLayout;
import java.lang.invoke.MethodHandle;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.OptionalDouble;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Calls of the C library. Each call has its own confined arena; nothing stays in memory after the call.
 *
 * <p>Input kinds: d double, i int, u unsigned 32-bit (as long), z size (as int), s series, m measured,
 * D double array, M measured array, U unsigned 64-bit array, C colour array, T text, G three arrays
 * (values, standard deviations, correlation). Output kinds: d, u, i, l, b, m, U uncertain, A astable, L LED resistor choice, W wire voltage drop,
 * I impedance, P pair, R resistor colours, V(n) uncertain array, F(n) double array, C(name) colours,
 * H series values.
 */
@SuppressWarnings("restricted")
final class Native {
    private static final String PROPERTY = "ricemath.circuits.lib";
    private static final String ENVIRONMENT = "RICEMATH_CIRCUITS_LIB";
    private static final Linker LINKER = Linker.nativeLinker();
    private static final MemoryLayout MEASURED = MemoryLayout.structLayout(ValueLayout.JAVA_DOUBLE, ValueLayout.JAVA_DOUBLE);
    private static final long DETAIL_SIZE = 132;
    private static final int SERIES_CAPACITY = 192;
    private static final Map<String, Sig> SIGS = new ConcurrentHashMap<>();
    private static final Object LOCK = new Object();
    private static SymbolLookup lookup;

    private record Sig(MethodHandle handle, String[] inKinds, String[] inNames, String[] outs) { }

    private Native() { }

    static String platform(String osName, String archName) {
        String os = osName.toLowerCase(java.util.Locale.ROOT);
        os = os.startsWith("windows") ? "windows" : os.contains("mac") || os.contains("darwin") ? "macos"
                : os.contains("linux") ? "linux" : os;
        String arch = archName.toLowerCase(java.util.Locale.ROOT);
        arch = switch (arch) {
            case "amd64", "x86_64" -> "x86_64";
            case "arm64", "aarch64" -> "aarch64";
            default -> arch;
        };
        return os + "-" + arch;
    }

    private static String fileName(String platform) {
        if (platform.startsWith("windows-")) {
            return "ricemath_circuits_capi.dll";
        }
        return platform.startsWith("macos-") ? "libricemath_circuits_capi.dylib" : "libricemath_circuits_capi.so";
    }

    private static SymbolLookup load() {
        String platform = platform(System.getProperty("os.name", ""), System.getProperty("os.arch", ""));
        String file = fileName(platform);
        String named = System.getProperty(PROPERTY);
        if (named == null || named.isEmpty()) {
            named = System.getenv(ENVIRONMENT);
        }
        try {
            if (named != null && !named.isEmpty()) {
                return SymbolLookup.libraryLookup(Path.of(named), Arena.global());
            }
            String resource = "/native/" + platform + "/" + file;
            try (InputStream packed = Native.class.getResourceAsStream(resource)) {
                if (packed == null) {
                    throw new IOException("jar has no " + resource);
                }
                Path directory = Files.createTempDirectory("ricemath-circuits-");
                // Register the directory first: deleteOnExit removes entries in reverse order.
                directory.toFile().deleteOnExit();
                Path temporary = directory.resolve(file);
                temporary.toFile().deleteOnExit();
                Files.copy(packed, temporary);
                Arena library = Arena.ofShared();
                try {
                    SymbolLookup loaded = SymbolLookup.libraryLookup(temporary, library);
                    Runtime.getRuntime().addShutdownHook(new Thread(() -> {
                        library.close();
                        try {
                            Files.deleteIfExists(temporary);
                            Files.deleteIfExists(directory);
                        } catch (IOException ignored) {
                            // deleteOnExit also retries after shutdown hooks have finished.
                        }
                    }, "ricemath-circuits-cleanup"));
                    return loaded;
                } catch (RuntimeException | Error error) {
                    library.close();
                    throw error;
                }
            }
        } catch (IllegalArgumentException | UnsatisfiedLinkError | IOException error) {
            throw new CircuitsException(CircuitsException.Kind.LIBRARY, "library", "cannot load " + file
                    + " for platform " + platform + ": set the system property " + PROPERTY
                    + " or the environment variable " + ENVIRONMENT + " to the path of the file " + file
                    + " (" + error.getMessage() + ")");
        }
    }

    private static SymbolLookup lookup() {
        synchronized (LOCK) {
            if (lookup == null) {
                lookup = load();
            }
            return lookup;
        }
    }

    private static Sig build(String name, String in, String out) {
        List<MemoryLayout> layouts = new ArrayList<>();
        List<String> kinds = new ArrayList<>();
        List<String> names = new ArrayList<>();
        for (String token : in.isEmpty() ? new String[0] : in.split(" ")) {
            String[] parts = token.split(":");
            kinds.add(parts[0]);
            names.add(parts.length > 1 ? parts[1] : "");
            switch (parts[0]) {
                case "d" -> layouts.add(ValueLayout.JAVA_DOUBLE);
                case "i", "u", "s" -> layouts.add(ValueLayout.JAVA_INT);
                case "z" -> layouts.add(ValueLayout.JAVA_LONG);
                case "m" -> layouts.add(MEASURED);
                case "D", "M", "U", "C", "T" -> {
                    layouts.add(ValueLayout.ADDRESS);
                    layouts.add(ValueLayout.JAVA_LONG);
                }
                case "G" -> {
                    layouts.add(ValueLayout.ADDRESS);
                    layouts.add(ValueLayout.ADDRESS);
                    layouts.add(ValueLayout.ADDRESS);
                }
                default -> throw new IllegalStateException("input kind " + parts[0]);
            }
        }
        String[] outs = out.isEmpty() ? new String[0] : out.split(" ");
        for (String o : outs) {
            layouts.add(ValueLayout.ADDRESS);
            if (o.equals("H")) {
                layouts.add(ValueLayout.JAVA_LONG);
                layouts.add(ValueLayout.ADDRESS);
            }
        }
        layouts.add(ValueLayout.ADDRESS);
        MemorySegment symbol = lookup().find("rm_circuits_" + name).orElseThrow(() -> new CircuitsException(
                CircuitsException.Kind.LIBRARY, "library", "the C library has no function rm_circuits_" + name));
        MethodHandle handle = LINKER.downcallHandle(symbol,
                FunctionDescriptor.of(ValueLayout.JAVA_INT, layouts.toArray(new MemoryLayout[0])));
        return new Sig(handle, kinds.toArray(new String[0]), names.toArray(new String[0]), outs);
    }

    private static CircuitsException invalid(String name, String reason) {
        return new CircuitsException(CircuitsException.Kind.INVALID, name, reason);
    }

    private static Object required(Object value, String name) {
        if (value == null) {
            throw new CircuitsException(CircuitsException.Kind.NULL, name, "must not be null");
        }
        return value;
    }

    private static MemorySegment doubles(Arena arena, double[] values, String name) {
        required(values, name);
        MemorySegment segment = arena.allocate(8L * Math.max(1, values.length), 8);
        MemorySegment.copy(values, 0, segment, ValueLayout.JAVA_DOUBLE, 0, values.length);
        return segment;
    }

    private static void putMeasured(MemorySegment segment, long offset, Measured m, String name) {
        required(m, name);
        segment.set(ValueLayout.JAVA_DOUBLE, offset, m.value());
        segment.set(ValueLayout.JAVA_DOUBLE, offset + 8, m.stdDev());
    }

    private static Uncertain.Warning warning(int code) {
        Uncertain.Warning[] all = Uncertain.Warning.values();
        return code >= 0 && code < all.length ? all[code] : Uncertain.Warning.NONE;
    }

    private static Uncertain uncertain(MemorySegment s, long offset) {
        return new Uncertain(s.get(ValueLayout.JAVA_DOUBLE, offset), s.get(ValueLayout.JAVA_DOUBLE, offset + 8),
                warning(s.get(ValueLayout.JAVA_INT, offset + 16)));
    }

    private static CircuitsException failure(int status, MemorySegment detail) {
        CircuitsException.Kind[] kinds = {null, CircuitsException.Kind.INVALID, CircuitsException.Kind.LENGTH,
            CircuitsException.Kind.OVERFLOW, CircuitsException.Kind.NULL, CircuitsException.Kind.INTERNAL};
        CircuitsException.Kind kind = status > 0 && status < kinds.length ? kinds[status] : CircuitsException.Kind.INTERNAL;
        return new CircuitsException(kind, text(detail, 4, 32), text(detail, 36, 96));
    }

    private static String text(MemorySegment detail, long offset, int max) {
        int n = 0;
        while (n < max && detail.get(ValueLayout.JAVA_BYTE, offset + n) != 0) {
            n++;
        }
        byte[] bytes = new byte[n];
        MemorySegment.copy(detail, ValueLayout.JAVA_BYTE, offset, bytes, 0, n);
        return new String(bytes, StandardCharsets.UTF_8);
    }

    /**
     * Calls one function of the C library.
     *
     * @param name the C name without the prefix rm_circuits_
     * @param in the kinds and names of the inputs, separated by spaces
     * @param out the kinds of the outputs, separated by spaces
     * @param args the Java arguments
     * @return the outputs, one Java object for each output kind
     */
    static Object[] call(String name, String in, String out, Object... args) {
        Sig sig = SIGS.computeIfAbsent(name + "|" + in + "|" + out, key -> build(name, in, out));
        try (Arena arena = Arena.ofConfined()) {
            List<Object> c = new ArrayList<>();
            Map<String, Object> named = new HashMap<>();
            int a = 0;
            for (int k = 0; k < sig.inKinds.length; k++) {
                String kind = sig.inKinds[k];
                String n = sig.inNames[k];
                Object v = kind.equals("G") ? null : required(args[a], n);
                if (!kind.equals("G")) {
                    named.put(n, v);
                }
                switch (kind) {
                    case "d" -> c.add((Double) v);
                    case "i" -> c.add((Integer) v);
                    case "u" -> {
                        long x = (Long) v;
                        if (x < 0 || x > 0xFFFFFFFFL) {
                            throw new CircuitsException(CircuitsException.Kind.OVERFLOW, n, "must be from 0 to 4294967295");
                        }
                        c.add((int) x);
                    }
                    case "z" -> {
                        int x = (Integer) v;
                        if (x < 0) {
                            throw new CircuitsException(CircuitsException.Kind.OVERFLOW, n, "must not be negative");
                        }
                        c.add((long) x);
                    }
                    case "s" -> c.add(((ESeries) v).ordinal());
                    case "m" -> {
                        MemorySegment s = arena.allocate(16, 8);
                        putMeasured(s, 0, (Measured) v, n);
                        c.add(s);
                    }
                    case "D" -> {
                        double[] x = (double[]) v;
                        c.add(doubles(arena, x, n));
                        c.add((long) x.length);
                    }
                    case "M" -> {
                        Measured[] x = (Measured[]) v;
                        MemorySegment s = arena.allocate(16L * Math.max(1, x.length), 8);
                        for (int i = 0; i < x.length; i++) {
                            putMeasured(s, 16L * i, x[i], n);
                        }
                        c.add(s);
                        c.add((long) x.length);
                    }
                    case "U" -> {
                        long[] x = (long[]) v;
                        MemorySegment s = arena.allocate(8L * Math.max(1, x.length), 8);
                        MemorySegment.copy(x, 0, s, ValueLayout.JAVA_LONG, 0, x.length);
                        c.add(s);
                        c.add((long) x.length);
                    }
                    case "C" -> {
                        Color[] x = (Color[]) v;
                        MemorySegment s = arena.allocate(4L * Math.max(1, x.length), 4);
                        for (int i = 0; i < x.length; i++) {
                            s.set(ValueLayout.JAVA_INT, 4L * i, ((Color) required(x[i], n)).ordinal());
                        }
                        c.add(s);
                        c.add((long) x.length);
                    }
                    case "T" -> {
                        byte[] x = ((String) v).getBytes(StandardCharsets.UTF_8);
                        MemorySegment s = arena.allocate(Math.max(1, x.length), 1);
                        MemorySegment.copy(x, 0, s, ValueLayout.JAVA_BYTE, 0, x.length);
                        c.add(s);
                        c.add((long) x.length);
                    }
                    default -> {
                        int size = Integer.parseInt(n);
                        double[] values = (double[]) args[a];
                        double[] devs = (double[]) args[a + 1];
                        double[][] corr = (double[][]) args[a + 2];
                        required(values, "values");
                        required(devs, "stdDevs");
                        if (values.length != size) {
                            throw new CircuitsException(CircuitsException.Kind.LENGTH, "values", "must have " + size + " items");
                        }
                        if (devs.length != size) {
                            throw new CircuitsException(CircuitsException.Kind.LENGTH, "stdDevs", "must have " + size + " items");
                        }
                        c.add(doubles(arena, values, "values"));
                        c.add(doubles(arena, devs, "stdDevs"));
                        if (corr == null) {
                            c.add(MemorySegment.NULL);
                        } else {
                            if (corr.length != size) {
                                throw new CircuitsException(CircuitsException.Kind.LENGTH, "correlation",
                                        "must have " + size + " rows");
                            }
                            double[] flat = new double[size * size];
                            for (int r = 0; r < size; r++) {
                                if (required(corr[r], "correlation") instanceof double[] row && row.length == size) {
                                    System.arraycopy(row, 0, flat, r * size, size);
                                } else {
                                    throw new CircuitsException(CircuitsException.Kind.LENGTH, "correlation",
                                            "each row must have " + size + " items");
                                }
                            }
                            c.add(doubles(arena, flat, "correlation"));
                        }
                        a += 2;
                    }
                }
                a++;
            }
            MemorySegment[] segments = new MemorySegment[sig.outs.length];
            long[] counts = new long[sig.outs.length];
            MemorySegment needed = null;
            for (int i = 0; i < sig.outs.length; i++) {
                String o = sig.outs[i];
                long size;
                switch (o.charAt(0)) {
                    case 'd', 'l' -> size = 8;
                    case 'u', 'i', 'b' -> size = 4;
                    case 'm' -> size = 16;
                    case 'U' -> size = 24;
                    case 'A', 'W' -> size = 40;
                    case 'L' -> size = 56;
                    case 'Q' -> size = 64;
                    case 'I' -> size = 32;
                    case 'P', 'R' -> size = 32;
                    case 'V' -> {
                        counts[i] = Integer.parseInt(o.substring(1));
                        size = 24 * counts[i];
                    }
                    case 'F' -> {
                        counts[i] = Integer.parseInt(o.substring(1));
                        size = 8 * counts[i];
                    }
                    case 'C' -> {
                        Object count = named.get(o.substring(1));
                        int n = count instanceof Integer x ? x : 0;
                        if (n > 64) {
                            throw invalid(o.substring(1), "must be 3, 4 or 5");
                        }
                        counts[i] = n;
                        size = 4L * Math.max(1, n);
                    }
                    case 'H' -> size = 2L * SERIES_CAPACITY;
                    default -> throw new IllegalStateException("output kind " + o);
                }
                segments[i] = arena.allocate(Math.max(8, size), 8);
                c.add(segments[i]);
                if (o.equals("H")) {
                    needed = arena.allocate(8, 8);
                    c.add((long) SERIES_CAPACITY);
                    c.add(needed);
                }
            }
            MemorySegment detail = arena.allocate(DETAIL_SIZE, 4);
            c.add(detail);
            int status = (int) sig.handle.invokeWithArguments(c);
            if (status != 0) {
                throw failure(status, detail);
            }
            Object[] result = new Object[sig.outs.length];
            for (int i = 0; i < result.length; i++) {
                MemorySegment s = segments[i];
                String o = sig.outs[i];
                switch (o.charAt(0)) {
                    case 'd' -> result[i] = s.get(ValueLayout.JAVA_DOUBLE, 0);
                    case 'l' -> result[i] = s.get(ValueLayout.JAVA_LONG, 0);
                    case 'u' -> result[i] = Integer.toUnsignedLong(s.get(ValueLayout.JAVA_INT, 0));
                    case 'i' -> result[i] = s.get(ValueLayout.JAVA_INT, 0);
                    case 'b' -> result[i] = s.get(ValueLayout.JAVA_INT, 0) != 0;
                    case 'm' -> result[i] = new Measured(s.get(ValueLayout.JAVA_DOUBLE, 0), s.get(ValueLayout.JAVA_DOUBLE, 8));
                    case 'U' -> result[i] = uncertain(s, 0);
                    case 'A' -> result[i] = new Astable555(s.get(ValueLayout.JAVA_DOUBLE, 0), s.get(ValueLayout.JAVA_DOUBLE, 8),
                            s.get(ValueLayout.JAVA_DOUBLE, 16), s.get(ValueLayout.JAVA_DOUBLE, 24), s.get(ValueLayout.JAVA_DOUBLE, 32));
                    case 'L' -> result[i] = new LedResistorChoice(s.get(ValueLayout.JAVA_DOUBLE, 0), s.get(ValueLayout.JAVA_DOUBLE, 8),
                            s.get(ValueLayout.JAVA_DOUBLE, 16), s.get(ValueLayout.JAVA_DOUBLE, 24), s.get(ValueLayout.JAVA_DOUBLE, 32),
                            s.get(ValueLayout.JAVA_DOUBLE, 40), s.get(ValueLayout.JAVA_DOUBLE, 48));
                    case 'Q' -> result[i] = new DividerChoice(s.get(ValueLayout.JAVA_DOUBLE, 0), s.get(ValueLayout.JAVA_DOUBLE, 8),
                            s.get(ValueLayout.JAVA_DOUBLE, 16), s.get(ValueLayout.JAVA_DOUBLE, 24), s.get(ValueLayout.JAVA_DOUBLE, 32),
                            s.get(ValueLayout.JAVA_DOUBLE, 40), s.get(ValueLayout.JAVA_DOUBLE, 48), s.get(ValueLayout.JAVA_DOUBLE, 56));
                    case 'W' -> result[i] = new WireVoltageDrop(s.get(ValueLayout.JAVA_DOUBLE, 0), s.get(ValueLayout.JAVA_DOUBLE, 8),
                            s.get(ValueLayout.JAVA_DOUBLE, 16), s.get(ValueLayout.JAVA_DOUBLE, 24), s.get(ValueLayout.JAVA_DOUBLE, 32));
                    case 'I' -> result[i] = new Impedance(s.get(ValueLayout.JAVA_DOUBLE, 0), s.get(ValueLayout.JAVA_DOUBLE, 8),
                            s.get(ValueLayout.JAVA_DOUBLE, 16), s.get(ValueLayout.JAVA_DOUBLE, 24));
                    case 'P' -> {
                        int k = s.get(ValueLayout.JAVA_INT, 0);
                        ResistorPair.Kind[] kinds = ResistorPair.Kind.values();
                        result[i] = new ResistorPair(k >= 0 && k < kinds.length ? kinds[k] : ResistorPair.Kind.SINGLE,
                                s.get(ValueLayout.JAVA_DOUBLE, 8), s.get(ValueLayout.JAVA_DOUBLE, 16),
                                s.get(ValueLayout.JAVA_DOUBLE, 24));
                    }
                    case 'R' -> result[i] = new ResistorColors(s.get(ValueLayout.JAVA_DOUBLE, 0), s.get(ValueLayout.JAVA_DOUBLE, 8),
                            s.get(ValueLayout.JAVA_INT, 16) != 0 ? OptionalDouble.of(s.get(ValueLayout.JAVA_DOUBLE, 24))
                                    : OptionalDouble.empty());
                    case 'V' -> {
                        Uncertain[] all = new Uncertain[(int) counts[i]];
                        for (int j = 0; j < all.length; j++) {
                            all[j] = uncertain(s, 24L * j);
                        }
                        result[i] = all;
                    }
                    case 'F' -> {
                        double[] all = new double[(int) counts[i]];
                        MemorySegment.copy(s, ValueLayout.JAVA_DOUBLE, 0, all, 0, all.length);
                        result[i] = all;
                    }
                    case 'C' -> {
                        Color[] all = new Color[(int) counts[i]];
                        Color[] known = Color.values();
                        for (int j = 0; j < all.length; j++) {
                            int k = s.get(ValueLayout.JAVA_INT, 4L * j);
                            all[j] = k >= 0 && k < known.length ? known[k] : Color.NONE;
                        }
                        result[i] = all;
                    }
                    default -> {
                        long n = needed.get(ValueLayout.JAVA_LONG, 0);
                        int[] all = new int[(int) Math.min(n, SERIES_CAPACITY)];
                        for (int j = 0; j < all.length; j++) {
                            all[j] = Short.toUnsignedInt(s.get(ValueLayout.JAVA_SHORT, 2L * j));
                        }
                        result[i] = all;
                    }
                }
            }
            return result;
        } catch (RuntimeException | Error error) {
            throw error;
        } catch (Throwable error) {
            throw new CircuitsException(CircuitsException.Kind.INTERNAL, "", String.valueOf(error));
        }
    }
}
