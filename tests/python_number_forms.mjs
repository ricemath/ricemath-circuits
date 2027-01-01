// Run the Python binding behavior checks after building the project's C library.
import { spawnSync } from "node:child_process";
import { resolve } from "node:path";
import assert from "node:assert/strict";
import test from "node:test";

const libraryName = process.platform === "win32" ? "ricemath_circuits_capi.dll"
  : process.platform === "darwin" ? "libricemath_circuits_capi.dylib" : "libricemath_circuits_capi.so";

test("Python number forms and existing fixture replay", { timeout: 60000 }, () => {
  const result = spawnSync("python3", ["-I", "-m", "unittest", "discover", "-s", "python/tests", "-p", "test_circuits.py"], {
    env: { ...process.env, RICEMATH_CIRCUITS_LIB: process.env.RICEMATH_CIRCUITS_LIB ?? resolve("target/debug", libraryName) },
    encoding: "utf8",
    timeout: 55000,
  });
  assert.equal(result.status, 0, `${result.stdout}${result.stderr}`);
});
