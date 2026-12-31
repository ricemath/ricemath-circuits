// The archive must work outside the checkout, without a build or network access.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdtemp, readFile, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import { isAbsolute, join, relative, resolve } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

const packageDir = fileURLToPath(new URL("../", import.meta.url));
const root = fileURLToPath(new URL("../../../", import.meta.url));

test("installed archive loads adjacent wasm and only contains declared files", { timeout: 55_000 }, async () => {
  const temp = await mkdtemp(join(tmpdir(), "circuits-npm-"));
  try {
    const fromRoot = relative(root, temp);
    assert.ok(fromRoot.startsWith("..") || isAbsolute(fromRoot), "install outside the repository");
    const manifest = JSON.parse(await readFile(join(packageDir, "package.json"), "utf8"));
    const cargo = await readFile(join(root, "Cargo.toml"), "utf8");
    assert.equal(manifest.version, cargo.match(/^version = "([^"]+)"/m)[1]);
    assert.equal(manifest.name, "@ricemath/circuits");
    assert.equal(Object.hasOwn(manifest, "private"), false);
    assert.equal(manifest.engines.node, ">=22");
    assert.equal(manifest.publishConfig.access, "public");
    assert.equal(manifest.repository.directory, "wasm/js");
    const npm = (args, cwd) => execFileSync("npm", [
      ...args, "--cache", join(temp, "cache"),
    ], { cwd, encoding: "utf8", timeout: 20_000 });
    const packed = JSON.parse(npm(["pack", "--json", "--offline", "--ignore-scripts", "--pack-destination", temp], packageDir));
    assert.equal(packed.length, 1);
    const archive = join(temp, packed[0].filename);
    const files = execFileSync("tar", ["-tzf", archive], { encoding: "utf8" }).trim().split("\n")
      .map((name) => {
        assert.ok(name.startsWith("package/"));
        return name.slice("package/".length);
      }).sort();
    assert.deepEqual(files, [...manifest.files, "package.json"].sort());
    assert.ok(files.includes("ricemath_circuits.wasm"));
    npm(["install", "--offline", "--no-audit", "--no-fund", "--ignore-scripts", "--package-lock=false", archive], temp);

    // The expected result and inputs come from the existing oracle fixture, never a typed fixture.
    const rows = (await readFile(join(root, "tests/data/reactance.tsv"), "utf8")).split("\n").map((line) => line.split("\t"));
    const row = rows.find((cells) => cells[0] === "fn" && cells[1] === "rc_cutoff_hz");
    assert.ok(row, "recorded rc_cutoff_hz result");
    const fixture = { args: row[2].split(/\s+/).map(Number), expected: Number(row[3]) };
    const child = `
      import assert from 'node:assert/strict';
      import { readFile } from 'node:fs/promises';
      import * as circuits from '@ricemath/circuits';
      const { mode, args, expected } = JSON.parse(await new Promise(resolve => {
        let input = ''; process.stdin.setEncoding('utf8');
        process.stdin.on('data', chunk => input += chunk);
        process.stdin.on('end', () => resolve(input));
      }));
      assert.equal(circuits.load, circuits.init);
      const url = import.meta.resolve('@ricemath/circuits/ricemath_circuits.wasm');
      const bytes = await readFile(new URL(url));
      if (mode === 'bytes') await circuits.load(bytes);
      else if (mode === 'module') await circuits.load(await WebAssembly.compile(bytes));
      else if (mode === 'browser' || mode === 'fetch-error') {
        globalThis.process = undefined;
        let fetched = false;
        globalThis.fetch = async target => {
          assert.equal(target.href, url);
          fetched = true;
          return new Response(bytes, { status: mode === 'fetch-error' ? 404 : 200 });
        };
        if (mode === 'fetch-error') {
          await assert.rejects(circuits.load(), /HTTP 404/);
          assert.ok(fetched);
        } else {
          await circuits.load();
          assert.ok(fetched);
        }
      } else await circuits.load();
      if (mode !== 'fetch-error') {
        const got = circuits.rcCutoffHz(...args);
        assert.ok(Math.abs(got - expected) <= Math.abs(expected) * 1e-12);
        assert.equal(circuits.liveBytes(), 0);
        await circuits.load();
      }
    `;
    for (const mode of ["default", "bytes", "module", "browser", "fetch-error"]) {
      execFileSync(process.execPath, ["--input-type=module", "--eval", child], {
        cwd: resolve(temp), input: JSON.stringify({ mode, ...fixture }), timeout: 10_000,
      });
    }
  } finally {
    await rm(temp, { recursive: true, force: true });
  }
});
