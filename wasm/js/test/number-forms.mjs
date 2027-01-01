// Compare every indexed form with its plain call or the generated exact answer.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import * as circuits from "../index.js";
import { signatures } from "../signatures.js";

await circuits.init();
const read = (path) => readFileSync(new URL(path, import.meta.url), "utf8");
const examples = JSON.parse(read("./number-form-examples.json"));
const camel = (s) => s.replace(/_(\w)/g, (_, c) => c.toUpperCase());
const pair = ([num, den]) => ({ num: BigInt(num), den: BigInt(den) });
const single = (value) => {
  if (typeof value === "number") return Math.fround(value);
  if (Array.isArray(value)) return value.map(single);
  if (value !== null && typeof value === "object") {
    return Object.fromEntries(Object.entries(value).map(([key, x]) => [key, single(x)]));
  }
  return value;
};
const outcome = (fn, args) => {
  try { return { value: fn(...args) }; }
  catch (error) {
    assert.ok(error instanceof circuits.CircuitsError);
    return { error: error.kind };
  }
};

test("coverage requires every indexed form, declaration and generated example", () => {
  const dts = read("../index.d.ts");
  const rows = read("../../../docs/number-forms.tsv").trim().split("\n").slice(1);
  for (const line of rows) {
    const cells = line.split("\t");
    const name = camel(cells[1]);
    for (const [column, ending] of [[3, "F32"], [5, "Ratio"], [6, "I64"]]) {
      const key = name + ending;
      if (cells[column] === "-") {
        assert.equal(circuits[key], undefined, `${key} must not be present`);
        continue;
      }
      assert.equal(typeof circuits[key], "function", key);
      assert.match(dts, new RegExp(`export function ${key}\\(`));
      assert.ok(examples.some((example) => example.name === name), `no example for ${key}`);
    }
  }
});

for (const example of examples) {
  const { name, plain, ratios, exact } = example;
  const sig = signatures[name];
  if (circuits[name + "F32"]) test(name + "F32 index example", () => {
    const args = plain.map((x, i) => ["f64", "f64s"].includes(sig.args[i].t) ? single(x) : x);
    assert.deepEqual(circuits[name + "F32"](...plain), single(circuits[name](...args)));
    assert.equal(circuits.liveBytes(), 0);
  });
  if (circuits[name + "Ratio"]) test(name + "Ratio index example", () => {
    const args = ratios.map((x, i) => sig.args[i].t === "f64" ? pair(x) :
      sig.args[i].t === "f64s" ? x.map(pair) : x);
    const got = circuits[name + "Ratio"](...args);
    if (exact) assert.deepEqual(got, pair(exact));
    else assert.deepEqual(got, circuits[name](...plain));
    // Integers and ratios can be mixed in one call.
    const mixed = args.map((x) => x?.den === 1n ? x.num : x);
    assert.deepEqual(circuits[name + "Ratio"](...mixed), got);
    assert.equal(circuits.liveBytes(), 0);
  });
  if (circuits[name + "I64"]) test(name + "I64 integer example", () => {
    const args = ratios.map((x, i) => sig.args[i].t === "f64" ? BigInt(x[0]) / BigInt(x[1]) :
      sig.args[i].t === "f64s" ? x.map(([num, den]) => BigInt(num) / BigInt(den)) : x);
    const ratio = args.map((x) => typeof x === "bigint" ? { num: x, den: 1n } :
      Array.isArray(x) ? x.map((num) => ({ num, den: 1n })) : x);
    assert.deepEqual(outcome(circuits[name + "I64"], args), outcome(circuits[name + "Ratio"], ratio));
    assert.equal(circuits.liveBytes(), 0);
  });
}

test("large integers remain exact or raise an error in rounded forms", () => {
  const large = (1n << 53n) + 1n;
  assert.deepEqual(circuits.identityRatio(large), { num: large, den: 1n });
  assert.deepEqual(circuits.identityI64(large), { num: large, den: 1n });
  assert.throws(() => circuits.dbFromPowerRatioRatio(large), circuits.CircuitsError);
  assert.throws(() => circuits.dbFromPowerRatioI64(large), circuits.CircuitsError);
  assert.throws(() => circuits.seriesRatio([large]), circuits.CircuitsError);
  assert.equal(circuits.liveBytes(), 0);
});

test("zero denominator, invalid types and signed 64-bit overflow are rejected", () => {
  for (const input of [{ num: 1n, den: 0n }, 1n << 63n, -(1n << 63n) - 1n,
    { num: 1n << 63n, den: 1n }, { num: 1n, den: 1n << 63n }, 1, null,
    { num: 1, den: 1n }]) {
    assert.throws(() => circuits.identityRatio(input), circuits.CircuitsError);
    assert.equal(circuits.liveBytes(), 0);
  }
  for (const input of [1n << 63n, -(1n << 63n) - 1n, 1]) {
    assert.throws(() => circuits.identityI64(input), circuits.CircuitsError);
  }
});

test("f32 inputs and outputs outside its finite range are errors", () => {
  assert.throws(() => circuits.identityF32(2 ** 128), circuits.CircuitsError);
  assert.throws(() => circuits.ohmsLawVoltageF32(2 ** 100, 2 ** 100), circuits.CircuitsError);
  assert.throws(() => circuits.seriesF32([2 ** 128]), circuits.CircuitsError);
  assert.throws(() => circuits.identityF32("1"), circuits.CircuitsError);
  assert.equal(circuits.liveBytes(), 0);
});
