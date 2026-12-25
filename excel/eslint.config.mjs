// Flat config for eslint 9 (the .eslintrc.json file serves eslint 6).
import { createRequire } from "node:module";
import { homedir } from "node:os";
import { join } from "node:path";

const prefix =
  process.env["RICEMATH_JS_TOOLS"] ?? join(homedir(), ".local/share/ricemath-js-tools");
const require = createRequire(join(prefix, "noop.js"));
const js = require("@eslint/js");

export default [
  js.configs.recommended,
  {
    files: ["test/**/*.mjs"],
    languageOptions: {
      ecmaVersion: 2022,
      sourceType: "module",
      globals: { process: "readonly", console: "readonly", URL: "readonly" },
    },
  },
];
