// Node tests of the Excel functions: coverage, replay of the fixtures of tests/data, errors, shapes of results.
// Run: node excel/test/replay.ts (after the wasm file is built)
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { functions } from "../src/generated.ts";
import { ExcelError } from "../src/runtime.ts";
import { signatures } from "../../wasm/js/signatures.js";

const root = fileURLToPath(new URL("../../", import.meta.url));
const readme = readFileSync(`${root}excel/README.md`, "utf8");
const listed = JSON.parse(readFileSync(`${root}excel/functions.json`, "utf8")) as {
  functions: { id: string; parameters: unknown[] }[];
};
let checks = 0;
const test = async (name: string, body: () => Promise<void> | void): Promise<void> => {
  await body();
  checks += 1;
  console.log(`ok ${name}`);
};
const call = (name: string, ...given: unknown[]): Promise<unknown> => {
  const fn = functions[name];
  assert.ok(fn, `no Excel function ${name}`);
  return fn(...given);
};
const nums = (s: string): number[] => s.trim().split(/\s+/).map(Number);

await test("each public function is an Excel function or is named with its reason on the page", () => {
  const sym = (s: string): string => s.replace("rm_circuits_", "");
  let excel = 0;
  for (const s of Object.values(signatures)) {
    const name = sym(s.sym);
    if (functions[name.toUpperCase()]) {
      excel += 1;
    } else {
      assert.ok(readme.includes(`\`${name}\``), `${name} is neither an Excel function nor on the page`);
    }
  }
  assert.ok(excel > 50);
  for (const f of listed.functions) {
    assert.ok(functions[f.id], `functions.json names ${f.id} with no code`);
    assert.ok(readme.includes(`\`${f.id}\``), `${f.id} is not on the page`);
  }
  assert.equal(listed.functions.length, Object.keys(functions).length - 1); // E_SERIES_VALUES is hand written
});

const rows: string[][] = [];
for (const file of ["reactance", "networks", "led_timer", "e_series", "color_wire"]) {
  for (const line of readFileSync(`${root}tests/data/${file}.tsv`, "utf8").split("\n")) {
    if (line && !line.startsWith("#")) rows.push(line.split("\t"));
  }
}

await test("the fixtures of tests/data give the same results in Excel functions as in Rust", async () => {
  let replayed = 0;
  for (const f of rows.filter((r) => r[0] === "fn")) {
    const id = (f[1] ?? "").toUpperCase();
    if (!functions[id]) continue;
    const got = (await call(id, ...nums(f[2] ?? ""))) as number | number[][];
    const flat = typeof got === "number" ? [got] : got.flat();
    const want = nums(f[3] ?? "");
    assert.equal(flat.length, want.length, `${id}: output count`);
    flat.forEach((g, i) => {
      const w = want[i] as number;
      assert.ok(Math.abs(g - w) <= 1e-12 * Math.max(Math.abs(w), Number.MIN_VALUE), `${id} ${i}: ${g} vs ${w}`);
    });
    replayed += 1;
  }
  assert.ok(replayed >= 50, `only ${replayed} rows replayed`);
  for (const f of rows.filter((r) => r[0] === "slice" && (r[1] === "series" || r[1] === "parallel"))) {
    const got = (await call((f[1] ?? "").toUpperCase(), [nums(f[2] ?? "")])) as number;
    const w = Number(f[3]);
    assert.ok(Math.abs(got - w) <= 1e-12 * Math.abs(w), `slice ${f[1]}`);
  }
});

await test("a range gives an array and an array result is a row", async () => {
  assert.equal(await call("SERIES", [[100, 200], [300, 400]]), 1000);
  const row = (await call("E_SERIES_VALUES", "E3")) as number[][];
  assert.deepEqual(row, [[100, 220, 470]]);
  const bands = (await call("RESISTOR_COLOR_CODE", 4700, 5, 4)) as string[][];
  assert.equal(bands[0]?.length, 4);
  assert.equal(await call("RESISTOR_FROM_MARK", "4R7"), 4.7);
});

await test("an input that the library rejects gives #NUM! or #VALUE! with the argument name", async () => {
  const fail = async (p: Promise<unknown>, code: string, name: string): Promise<void> => {
    await assert.rejects(p, (e: unknown) => e instanceof ExcelError && e.code === code && e.message.startsWith(`${name}:`));
  };
  await fail(call("RC_CUTOFF_HZ", -1, 1e-7), "#NUM!", "r");
  await fail(call("RC_CUTOFF_HZ", "abc", 1e-7), "#VALUE!", "r");
  await fail(call("NEAREST_E_SERIES", 100, "E13"), "#VALUE!", "series");
  await fail(call("RESISTOR_FROM_MARK", "??"), "#VALUE!", "text");
  await fail(call("PARALLEL", [[1, "x"]]), "#VALUE!", "values");
});

console.log(`${checks} checks passed`);
