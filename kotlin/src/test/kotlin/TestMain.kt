import com.ricemath.circuits.Color
import com.ricemath.circuits.CircuitsException
import com.ricemath.circuits.ESeries
import com.ricemath.circuits.Fraction
import com.ricemath.circuits.Measured
import com.ricemath.circuits.PartPair
import com.ricemath.circuits.ResistorPair
import com.ricemath.circuits.kotlin.*
import java.lang.reflect.Method
import java.lang.reflect.Modifier
import java.nio.file.Files
import java.nio.file.Path

// Tests of the Kotlin package. Run: TestMainKt <coverage|replay|errors|page>. A failure is an exception.
private const val TOLERANCE = 1e-12
private val WRAPPER = Class.forName("com.ricemath.circuits.kotlin.CircuitsKt")

private fun root(): Path {
    var p: Path? = Path.of("").toAbsolutePath()
    while (p != null && !Files.exists(p.resolve("capi/include/ricemath_circuits.h"))) p = p.parent
    return p ?: throw IllegalStateException("run from inside the repository")
}

private fun check(ok: Boolean, what: String) {
    if (!ok) throw AssertionError(what)
}

private fun close(got: Double, want: Double, what: String) {
    val scale = maxOf(Math.abs(want), java.lang.Double.MIN_VALUE)
    check(Math.abs(got - want) <= TOLERANCE * scale, "$what: got $got, want $want")
}

private fun camel(snake: String): String {
    val b = StringBuilder()
    var up = false
    for (c in snake) {
        if (c == '_') up = true else { b.append(if (up) c.uppercaseChar() else c); up = false }
    }
    return b.toString()
}

private fun nums(text: String): DoubleArray = text.trim().split(Regex("\\s+")).map { it.toDouble() }.toDoubleArray()

private fun wrapperMethods(): List<Method> =
    WRAPPER.declaredMethods.filter { Modifier.isPublic(it.modifiers) && Modifier.isStatic(it.modifiers) && !it.name.contains('$') }

private fun headerNames(): List<String> {
    val header = Files.readString(root().resolve("capi/include/ricemath_circuits.h"))
    return Regex("^[\\w\\s*]*?\\brm_circuits_(\\w+)\\(", RegexOption.MULTILINE).findAll(header)
        .map { it.groupValues[1] }.filter { it != "detail_t" }.toList()
}

private fun coverage() {
    val names = headerNames()
    check(names.isNotEmpty(), "no function found in the C headers")
    val dir = root().resolve("kotlin/src/main/kotlin/com/ricemath/circuits/kotlin")
    val source = Files.list(dir).use { s -> s.filter { it.toString().endsWith(".kt") }.toList() }
        .joinToString("\n") { Files.readString(it) }
    val reasons = Files.readAllLines(root().resolve("kotlin/not-in-this-package.tsv"))
        .filter { it.isNotBlank() && !it.startsWith("#") }.associate {
            val f = it.split("\t")
            check(f.size == 2 && f[1].isNotBlank(), "not-in-this-package.tsv: a line needs a function, a tab and a reason: $it")
            f[0].removePrefix("rm_circuits_") to f[1]
        }
    val page = Files.readString(root().resolve("kotlin/README.md"))
    val missing = names.filter { !source.contains("JavaCircuits.${camel(it)}(") && it !in reasons }
    check(missing.isEmpty(), "no Kotlin call and no line in not-in-this-package.tsv for: ${missing.joinToString(", ")}")
    for (name in names) {
        if (name in reasons) {
            check(page.contains(name), "the page does not name $name")
        } else {
            check(page.contains("`${camel(name)}(") || page.contains("`${camel(name)}`"),
                "the page does not list ${camel(name)}")
        }
    }
    println("coverage ok: ${names.size} functions, ${reasons.size} with no call")
}

private fun flat(value: Any?, out: MutableList<Double>) {
    when (value) {
        is Number -> out.add(value.toDouble())
        is DoubleArray -> value.forEach { out.add(it) }
        is Array<*> -> value.forEach { flat(it, out) }
        is java.util.OptionalDouble -> if (value.isPresent) out.add(value.asDouble)
        null -> {}
        else -> if (value.javaClass.isRecord) {
            for (c in value.javaClass.recordComponents) flat(c.accessor.invoke(value), out)
        }
    }
}

private fun convert(v: Double, type: Class<*>): Any? = when (type) {
    Double::class.javaPrimitiveType -> v
    Int::class.javaPrimitiveType -> v.toInt()
    Long::class.javaPrimitiveType -> v.toLong()
    else -> null
}

private fun replayFn(f: List<String>, replayed: MutableSet<String>): Boolean {
    val input = nums(f[2])
    val name = camel(f[1])
    val m = wrapperMethods().firstOrNull { it.name == name && it.parameterCount == input.size } ?: return false
    val call = input.indices.map { convert(input[it], m.parameterTypes[it]) }
    if (call.any { it == null }) return false
    val got = mutableListOf<Double>()
    flat(m.invoke(null, *call.toTypedArray()), got)
    val want = nums(f[3])
    check(got.size == want.size, "${f[1]}: output count ${got.size} and ${want.size}")
    for (i in want.indices) close(got[i], want[i], "${f[1]} output $i")
    replayed.add(name)
    return true
}

private fun replayOther(f: List<String>): Boolean {
    when (f[0]) {
        "exact" -> {
            val values = f[1].trim().split(Regex("\\s+")).map { java.lang.Long.parseUnsignedLong(it) }.toLongArray()
            val r: Fraction = parallelExact(values)
            check(java.lang.Long.toUnsignedString(r.numerator) == f[2] &&
                java.lang.Long.toUnsignedString(r.denominator) == f[3], "exact ${f[1]}")
        }
        "slice" -> {
            if (f[1] != "series" && f[1] != "parallel") return false
            val got = if (f[1] == "series") series(nums(f[2])) else parallel(nums(f[2]))
            close(got, f[3].toDouble(), "slice ${f[1]}")
        }
        "divider" -> {
            val p: PartPair = dividerBestPair(f[2].toDouble(), ESeries.valueOf(f[1]), f[3].toDouble(), f[4].toDouble())
            check(p.first == f[5].toDouble() && p.second == f[6].toDouble(), "divider ${f[1]} ${f[2]}")
        }
        "pair" -> {
            if (f[3] != "single" && f[3] != "series" && f[3] != "parallel") return false
            val p: ResistorPair = resistorBestPair(f[2].toDouble(), ESeries.valueOf(f[1]))
            check(p.kind.name.equals(f[3], ignoreCase = true), "pair kind ${f[2]}")
        }
        else -> return false
    }
    return true
}

private fun replay() {
    val replayed = mutableSetOf<String>()
    var rows = 0
    var other = 0
    val files = Files.list(root().resolve("tests/data")).use { s ->
        s.filter { it.toString().endsWith(".tsv") }.sorted().toList()
    }
    for (file in files) {
        for (line in Files.readAllLines(file)) {
            if (line.isEmpty() || line.startsWith("#")) continue
            val f = line.split("\t")
            if (f[0] == "fn") { if (replayFn(f, replayed)) rows++ } else if (replayOther(f)) other++
        }
    }
    check(rows >= 100, "only $rows fixture rows replayed")
    check(other >= 50, "only $other other fixture rows replayed")
    val none = wrapperMethods().map { it.name }.toSortedSet().filter { it !in replayed }
    println("replay ok: $rows fn rows, $other other rows, double only (the library has no float form)")
    println("no replay data (no row in tests/data for the call, not a failure): ${none.joinToString(", ")}")
}

private fun caught(call: () -> Unit): CircuitsException {
    try { call() } catch (e: CircuitsException) { return e }
    throw AssertionError("no exception")
}

private fun errors() {
    var e = caught { rcCutoffHz(r = -1.0, c = 1e-7) }
    check(e.kind() == CircuitsException.Kind.INVALID && e.argument() == "r" && e.reason().isNotEmpty(), "rc_cutoff_hz: $e")
    e = caught { parallel(DoubleArray(0)) }
    check(e.kind() != null, "empty slice: $e")
    e = caught { resistorColorCode(value = 4700.0, tolerancePercent = 5.0, bands = 9) }
    check(e.argument() == "bands", "bands: $e")
    e = caught { adcVoltage(code = 1L shl 40, vRef = 5.0, bits = 8) }
    check(e.kind() == CircuitsException.Kind.OVERFLOW && e.argument() == "code", "overflow: $e")
    e = caught { parallelExact(longArrayOf(0, 1)) }
    check(e.kind() != null, "zero: $e")
    e = caught { series(doubleArrayOf(1.0, Double.NaN)) }
    check(e.kind() == CircuitsException.Kind.INVALID, "nan: $e")
    e = caught { rcCutoffHzPropagate(doubleArrayOf(1.0), doubleArrayOf(0.1)) }
    check(e.kind() == CircuitsException.Kind.LENGTH, "length: $e")
    close(rcCutoffHz(r = 10000.0, c = 1e-8), 1591.5494309189535, "after errors")
    check(resistorColorCode(value = 4700.0, tolerancePercent = 5.0, bands = 4)[0] == Color.YELLOW, "colours")
    check(eSeriesValues(ESeries.E3).size == 3, "e3 values")
    val u = bandwidthHzU(Measured(1000.0, 10.0), Measured(5.0, 0.1))
    close(u.value, 200.0, "uncertain value")
    check(u.stdDev > 0.0, "std dev")
    println("errors ok")
}

private fun page() {
    val page = Files.readString(root().resolve("kotlin/README.md"))
    check(!page.contains("<!-- package: in preparation -->"), "the page says: in preparation")
    for (part in listOf("## Install", "## Example", "## How to read an error", "## Functions", "## Release notes",
        "Output:\n\n```text\n", "```kotlin\n", "<!-- functions:begin", "<!-- functions:end -->")) {
        check(page.contains(part), "the page has no part: $part")
    }
    for (m in wrapperMethods()) {
        check(page.contains("`${m.name}(") || page.contains("`${m.name}`"), "the page does not list ${m.name}")
    }
    println("page ok")
}

fun main(args: Array<String>) {
    when (args.firstOrNull()) {
        "coverage" -> coverage()
        "replay" -> replay()
        "errors" -> errors()
        "page" -> page()
        else -> throw IllegalArgumentException("usage: TestMainKt coverage|replay|errors|page")
    }
}
