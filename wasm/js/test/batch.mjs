// Batch calls use the scalar fixtures and compare each valid result bit for bit.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import * as api from "../index.js";

await api.init(readFileSync(new URL("../ricemath_circuits.wasm", import.meta.url)));
const names = ["ohms_law_voltage", "voltage_divider", "rc_cutoff_hz",
  "lc_resonance_hz", "led_resistor", "db_from_power_ratio"];
const camel = (s) => s.replace(/_(\w)/g, (_, c) => c.toUpperCase());
const fixtures = ["networks", "reactance", "led_timer"].flatMap((file) =>
  readFileSync(new URL(`../../../tests/data/${file}.tsv`, import.meta.url), "utf8")
    .split("\n").map((line) => line.split("\t")));
const bits = (value) => new BigUint64Array(new Float64Array([value]).buffer)[0];
for (const name of names) {
  const scalar = api[camel(name)];
  const batch = api[camel(`${name}_batch`)];
  assert.equal(typeof batch, "function", `missing ${name}_batch`);
  const rows = fixtures.filter((f) => f[0] === "fn" && f[1] === name)
    .map((f) => f[2].split(/\s+/).map(Number));
  assert.ok(rows.length, name);
  for (const length of [0, 1, 63, 64, 65, 200]) {
    const inputs = rows[0].map((_, column) => Float64Array.from(
      { length }, (_, i) => rows[i % rows.length][column]));
    const expected = Array.from({ length }, (_, i) => scalar(...inputs.map((c) => c[i])));
    const out = new Float64Array(length);
    assert.equal(batch(...inputs, out), undefined);
    assert.deepEqual(Array.from(out, bits), expected.map(bits));
    for (let column = 0; column < inputs.length; column += 1) {
      const mismatch = inputs.map((c) => c.slice());
      mismatch[column] = new Float64Array(length + 1);
      out.fill(Infinity);
      assert.throws(() => batch(...mismatch, out), (e) => e.kind === "length");
      assert.ok(out.every((v) => v === Infinity));
      if (!length) continue;
      for (const bad of [NaN, Infinity, -Number.MAX_VALUE]) {
        const broken = inputs.map((c) => c.slice());
        broken[column][Math.floor(length / 2)] = bad;
        const expectedRows = Array.from({ length }, (_, i) => {
          try { return { value: scalar(...broken.map((c) => c[i])) }; }
          catch (error) { return { error }; }
        });
        let error;
        try { batch(...broken, out); } catch (caught) { error = caught; }
        const first = expectedRows.findIndex((r) => r.error);
        assert.equal(error?.index ?? -1, first);
        expectedRows.forEach((row, i) => {
          if (row.error) {
            assert.ok(Number.isNaN(out[i]));
            if (i === first) {
              assert.equal(error.kind, row.error.kind);
              assert.equal(error.argument, row.error.argument);
              assert.equal(error.reason, row.error.reason);
            }
          } else assert.equal(bits(out[i]), bits(row.value));
        });
      }
    }
    const overlap = inputs[0].slice();
    batch(overlap, ...inputs.slice(1), overlap);
    assert.deepEqual(Array.from(overlap, bits), expected.map(bits));
    assert.throws(() => batch(...inputs, []), (e) => e.kind === "invalid");
    assert.equal(api.liveBytes(), 0);
  }
}
console.log("six JavaScript batches: scalar bits, lengths, row errors, overlap and released memory passed");
