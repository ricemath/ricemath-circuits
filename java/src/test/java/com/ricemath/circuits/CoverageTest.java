package com.ricemath.circuits;

import java.nio.file.Files;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Every function of the C header has a Java method or a named reason in java/README.md. */
public final class CoverageTest {
    /** Functions with no Java method. The list is empty: each function has a method. */
    private static final Set<String> EXCEPTIONS = Set.of();

    private CoverageTest() { }

    /**
     * Runs the test.
     *
     * @param args not used
     * @throws Exception when the files cannot be read
     */
    public static void main(String[] args) throws Exception {
        String header = Files.readString(Check.root().resolve("capi/include/ricemath_circuits.h"));
        String readme = Files.readString(Check.root().resolve("java/README.md"));
        Matcher m = Pattern.compile("^int32_t rm_circuits_(\\w+)\\(", Pattern.MULTILINE).matcher(header);
        Set<String> methods = new HashSet<>();
        for (java.lang.reflect.Method method : Circuits.class.getDeclaredMethods()) {
            if (java.lang.reflect.Modifier.isPublic(method.getModifiers())) {
                methods.add(method.getName());
            }
        }
        int count = 0;
        while (m.find()) {
            if (m.group(1).matches(".*_(f32|ratio|i64)$")
                    && header.contains("rm_circuits_" + m.group(1).replaceFirst("_(f32|ratio|i64)$", "") + "(")) {
                Check.that(readme.contains("Number types"), "page explains number forms");
                continue;
            }
            String name = Check.camel(m.group(1));
            count++;
            if (methods.contains(name)) {
                Check.that(readme.contains("`" + name + "("), "java/README.md does not list " + name);
            } else {
                Check.that(EXCEPTIONS.contains(m.group(1)) && readme.contains(m.group(1)),
                        "no Java method and no named reason for " + m.group(1));
            }
        }
        Check.that(count > 150, "the header has " + count + " functions");
        List<String> lines = Files.readAllLines(Check.root().resolve("java/README.md"));
        Check.that(lines.stream().anyMatch(l -> l.startsWith("## Functions with no Java method")),
                "java/README.md has no section for the functions with no Java method");
        System.out.println("CoverageTest ok: " + count + " functions");
    }
}
