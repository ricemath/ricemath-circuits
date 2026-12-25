// Flat config: strict type-checked rules for the TypeScript of the add-in; the Node test is plain JavaScript.
import js from "@eslint/js";
import tseslint from "typescript-eslint";

export default tseslint.config(
  { ignores: ["dist/**", "node_modules/**"] },
  js.configs.recommended,
  {
    files: ["src/**/*.ts"],
    extends: [...tseslint.configs.strictTypeChecked],
    languageOptions: { parserOptions: { project: "./tsconfig.json", tsconfigRootDir: import.meta.dirname } },
  },
  {
    files: ["test/**/*.mjs"],
    languageOptions: { globals: { console: "readonly" } },
  },
);
