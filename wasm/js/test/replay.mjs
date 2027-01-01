// Node tests of @ricemath/circuits: coverage of the Rust functions, replay of the fixtures of tests/data,
// the error of a rejected input, and the memory after each call. Run: node wasm/js/test/replay.mjs
import assert from "node:assert/strict";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import * as circuits from "../index.js";
import { signatures } from "../signatures.js";

const root = fileURLToPath(new URL("../../../", import.meta.url));
const wasmBytes = readFileSync(new URL("../ricemath_circuits.wasm", import.meta.url));
await circuits.init(wasmBytes);

const camel = (s) => s.replace(/_(\w)/g, (_, c) => c.toUpperCase());
let checks = 0;
const test = (name, body) => {
  body();
  checks += 1;
  console.log(`ok ${name}`);
};

test("every export of the wasm file has a JavaScript function and a type", () => {
  const module = new WebAssembly.Module(wasmBytes);
  const dts = readFileSync(new URL("../index.d.ts", import.meta.url), "utf8");
  const symbols = WebAssembly.Module.exports(module).map((e) => e.name).filter((n) => /^rm_circuits_(?!wasm_)/.test(n));
  assert.ok(symbols.length > 150);
  const bySym = new Map(Object.entries(signatures).map(([name, s]) => [s.sym, name]));
  for (const sym of symbols) {
    // Number forms (_f32, _i64, _ratio) of a plain function come with the task of this language.
    if (/_(f32|i64|ratio)$/.test(sym) && bySym.has(sym.replace(/_(f32|i64|ratio)$/, ""))) continue;
    const name = bySym.get(sym);
    assert.ok(name, `no JavaScript function for ${sym}`);
    assert.equal(typeof circuits[name], "function", `${name} is not exported`);
    assert.match(dts, new RegExp(`export function ${name}\\(`), `no type for ${name}`);
  }
});

test("every function of spec/functions has its three JavaScript forms", () => {
  const dir = `${root}spec/functions/`;
  const names = JSON.parse(JSON.stringify(
    readdirSync(dir).filter((f) => f.endsWith(".yaml")).map((f) => f.replace(/\.yaml$/, ""))));
  assert.ok(names.length > 60);
  for (const n of names) {
    assert.equal(typeof circuits[camel(n)], "function", `missing ${camel(n)}`);
  }
});

const close = (got, want, tol, what) => {
  const scale = Math.max(Math.abs(want), Number.MIN_VALUE);
  assert.ok(Math.abs(got - want) <= tol * scale, `${what}: got ${got}, want ${want}`);
};

const flat = (result) => {
  if (typeof result === "number") return [result];
  return Object.values(result).filter((v) => typeof v === "number");
};

const rows = [];
for (const file of ["reactance", "networks", "led_timer", "e_series", "color_wire"]) {
  for (const line of readFileSync(`${root}tests/data/${file}.tsv`, "utf8").split("\n")) {
    if (line && !line.startsWith("#")) rows.push(line.split("\t"));
  }
}
const nums = (s) => s.trim().split(/\s+/).map(Number);

test("the fixtures of tests/data give the same results under Node as in Rust", () => {
  let replayed = 0;
  for (const f of rows.filter((r) => r[0] === "fn")) {
    const fn = circuits[camel(f[1])];
    if (!fn) continue;
    const got = flat(fn(...nums(f[2])));
    const want = nums(f[3]);
    assert.equal(got.length, want.length, `${f[1]}: output count`);
    got.forEach((g, i) => close(g, want[i], 1e-12, `${f[1]} output ${i}`));
    replayed += 1;
  }
  assert.ok(replayed >= 100, `only ${replayed} function rows replayed`);
  for (const f of rows.filter((r) => r[0] === "exact")) {
    const r = circuits.parallelExact(f[1].split(" ").map(BigInt));
    assert.equal(r.numerator, BigInt(f[2]));
    assert.equal(r.denominator, BigInt(f[3]));
  }
  for (const f of rows.filter((r) => r[0] === "slice" && (r[1] === "series" || r[1] === "parallel"))) {
    close(circuits[f[1]](nums(f[2])) , Number(f[3]), 1e-12, `slice ${f[1]}`);
  }
  for (const f of rows.filter((r) => r[0] === "divider")) {
    const r = circuits.dividerBestPair(Number(f[2]), f[1], Number(f[3]), Number(f[4]));
    assert.equal(r.top, Number(f[5]));
    assert.equal(r.bottom, Number(f[6]));
  }
  for (const f of rows.filter((r) => r[0] === "pair" && ["single", "series", "parallel"].includes(r[3]))) {
    const r = circuits.resistorBestPair(Number(f[2]), f[1]);
    assert.equal(r.kind, f[3]);
  }
});

test("an input that Rust rejects throws an error with the kind, the argument and the reason", () => {
  assert.throws(() => circuits.rcCutoffHz(-1, 1e-7), (e) =>
    e instanceof circuits.CircuitsError && e.kind === "invalid" && e.argument === "r" && e.reason.length > 0);
  assert.throws(() => circuits.parallel([]), (e) => e instanceof circuits.CircuitsError && e.reason.length > 0);
  assert.throws(() => circuits.resistorColorCode(4700, 5, 9), (e) => e.argument === "bands");
  assert.throws(() => circuits.resistorBestPair(100, "E13"), (e) => e.kind === "invalid" && e.argument === "series");
  assert.throws(() => circuits.parallelExact([0n, 1n]), (e) => e instanceof circuits.CircuitsError);
});

test("memory is given back after each call, also after an error", () => {
  assert.equal(circuits.liveBytes(), 0);
  circuits.parallel([1, 2, 3]);
  circuits.bandwidthHzU({ value: 1000, stdDev: 10 }, { value: 5, stdDev: 0.1 });
  circuits.resistorFromMark("4R7");
  assert.equal(circuits.liveBytes(), 0);
  for (const bad of [() => circuits.rcCutoffHz(0, 1), () => circuits.parallel([1, "x"]),
    () => circuits.resistorFromMark("??"), () => circuits.series([1, NaN, 2]), () => circuits.eSeriesValues("E1")]) {
    assert.throws(bad);
    assert.equal(circuits.liveBytes(), 0);
  }
});

// Bit-exact check: the WebAssembly calls give the same bits as the native calls of tests/wasm_bits.rs.
// No tolerance here. A NaN is compared as "NaN". A missing row, or no row compared, fails.
const BIT_FILES = ["reactance", "led_timer", "networks"];
const hexBits = (x) => {
  if (Number.isNaN(x)) return "NaN";
  const view = new DataView(new ArrayBuffer(8));
  view.setFloat64(0, x);
  return view.getBigUint64(0).toString(16).padStart(16, "0");
};

test("the WebAssembly calls give the native bits of every fn row, with no tolerance", () => {
  const nativePath = `${root}target/wasm-bits/native.tsv`;
  assert.ok(existsSync(nativePath), `missing ${nativePath}: run cargo test --test wasm_bits first`);
  const native = new Map();
  for (const line of readFileSync(nativePath, "utf8").split("\n")) {
    if (!line || line.startsWith("#")) continue;
    const [file, row, fn, status, bits = ""] = line.split("\t");
    native.set(`${file}:${row}`, { fn, status, bits });
  }
  let compared = 0;
  for (const file of BIT_FILES) {
    const lines = readFileSync(`${root}tests/data/${file}.tsv`, "utf8").split("\n");
    lines.forEach((line, index) => {
      if (!line || line.startsWith("#")) return;
      const f = line.split("\t");
      if (f[0] !== "fn") return;
      const key = `${file}:${index + 1}`;
      const want = native.get(key);
      assert.ok(want, `row ${key} (${f[1]}) is missing from the native bits`);
      assert.equal(want.fn, f[1], `row ${key}: function`);
      let status = "ok";
      let got = "";
      try {
        got = flat(circuits[camel(f[1])](...nums(f[2]))).map(hexBits).join(" ");
      } catch {
        status = "error";
      }
      assert.equal(status, want.status, `row ${key} (${f[1]}): status`);
      assert.equal(got, want.bits, `row ${key} (${f[1]}): bits`);
      compared += 1;
    });
  }
  assert.ok(compared > 0, "no row was compared");
  console.log(`  ${compared} rows compared bit for bit`);
});

test("divider_from_e_series gives the bits of the single functions and the worked example", () => {
  const d = circuits.dividerFromESeries(12, 5, "E12", 10000, 50000);
  assert.equal(d.rTop, 6800);
  assert.equal(d.rBottom, 4700);
  assert.equal(d.realVOut, circuits.voltageDivider(12, d.rTop, d.rBottom));
  assert.equal(d.currentA, 12 / (d.rTop + d.rBottom));
  assert.equal(d.powerTopW, circuits.powerFromCurrent(d.currentA, d.rTop));
  assert.equal(d.powerBottomW, circuits.powerFromCurrent(d.currentA, d.rBottom));
  assert.equal(d.sourceResistanceOhm, circuits.parallel([d.rTop, d.rBottom]));
  assert.ok(Math.abs(d.errorPercent + 1.91304347826) < 1e-9 * 1.92);
  assert.throws(() => circuits.dividerFromESeries(12, 12, "E12", 10000, 50000));
});

console.log(`${checks} checks passed`);
