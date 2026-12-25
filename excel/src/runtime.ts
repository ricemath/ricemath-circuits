// Runtime of the Excel functions: calls the wasm package, turns its errors into Excel errors, shapes results.
import * as circuits from "../../wasm/js/index.js";

export interface Arg {
  n: string;
  t: string;
}
export interface Spec {
  call: string;
  args: Arg[];
  scalar: boolean;
}
export type ExcelFunction = (...given: unknown[]) => Promise<unknown>;
type Cell = number | string | boolean;

/** The error that Excel shows: `code` is `#VALUE!` or `#NUM!`; `message` names the argument. */
export class ExcelError extends Error {
  readonly code: "#VALUE!" | "#NUM!";
  constructor(code: "#VALUE!" | "#NUM!", message: string) {
    super(message);
    this.name = "ExcelError";
    this.code = code;
  }
}

interface HostErrors {
  Error: new (code: string, message: string) => Error;
  ErrorCode: { invalidValue: string; numberError: string };
}

/** In Excel the host class is used, so that the cell shows the code. Under Node the local class is used. */
function raise(code: "#VALUE!" | "#NUM!", message: string): Error {
  const host = (globalThis as { CustomFunctions?: HostErrors }).CustomFunctions;
  if (host) {
    return new host.Error(code === "#VALUE!" ? host.ErrorCode.invalidValue : host.ErrorCode.numberError, message);
  }
  return new ExcelError(code, message);
}

/** An input of the wrong shape, found before the library is called. */
class ArgError extends Error {
  constructor(
    readonly argument: string,
    readonly reason: string,
  ) {
    super(`${argument}: ${reason}`);
  }
}

const TEXT_ARGS = new Set(["series", "text", "colors"]);

/** `#VALUE!` for an input of the wrong kind, `#NUM!` for a number that the library rejects. */
export function toExcelError(error: unknown, spec: Spec): Error {
  if (error instanceof ArgError) return raise("#VALUE!", error.message);
  if (!(error instanceof circuits.CircuitsError)) {
    return raise("#VALUE!", error instanceof Error ? error.message : String(error));
  }
  const text = spec.args.some((a) => a.n === error.argument && TEXT_ARGS.has(a.t));
  const wrongKind = error.reason.startsWith("must be") && !text ? true : text;
  const code = wrongKind || error.kind === "length" ? "#VALUE!" : "#NUM!";
  const name = error.argument === "" ? "input" : error.argument;
  return raise(code, `${name}: ${error.reason}`);
}

function flatten(value: unknown, out: Cell[]): Cell[] {
  if (Array.isArray(value)) {
    for (const item of value) flatten(item, out);
  } else if (value !== null && typeof value === "object") {
    for (const item of Object.values(value)) flatten(item, out);
  } else if (value === null || value === undefined) {
    out.push("");
  } else if (typeof value === "bigint") {
    out.push(Number(value));
  } else {
    out.push(value as Cell);
  }
  return out;
}

/** A range arrives as rows of cells; the library takes one list. */
function toList(value: unknown, name: string): unknown[] {
  if (!Array.isArray(value)) return [value];
  const cells = (value as unknown[]).flat(1);
  if (cells.some((c) => Array.isArray(c))) throw new ArgError(name, "must be a range of cells");
  return cells.filter((c) => c !== "" && c !== null);
}

let ready: Promise<void> | undefined;
const start = (): Promise<void> => (ready ??= circuits.init());

type Lib = Record<string, (...given: unknown[]) => unknown>;

export function define(specs: Record<string, Spec>): Record<string, ExcelFunction> {
  const table: Record<string, ExcelFunction> = {};
  for (const [name, spec] of Object.entries(specs)) {
    table[name] = async (...given: unknown[]): Promise<unknown> => {
      await start();
      try {
        const args = spec.args.map((a, i) => (a.t === "f64s" || a.t === "colors" ? toList(given[i], a.n) : given[i]));
        const run = (circuits as unknown as Lib)[spec.call];
        if (!run) throw new ArgError("function", `no library function ${spec.call}`);
        const cells = flatten(run(...args), []);
        return spec.scalar ? cells[0] : [cells];
      } catch (error) {
        throw toExcelError(error, spec);
      }
    };
  }
  table.E_SERIES_VALUES = async (series: unknown): Promise<unknown> => {
    await start();
    try {
      return [circuits.eSeriesValues(series as circuits.Series)];
    } catch (error) {
      throw toExcelError(error, { call: "eSeriesValues", args: [{ n: "series", t: "series" }], scalar: false });
    }
  };
  return table;
}

/** Binds each function to its name in Excel. Does nothing outside Excel. */
export function register(table: Record<string, ExcelFunction>): void {
  const host = (globalThis as { CustomFunctions?: { associate(id: string, fn: ExcelFunction): void } }).CustomFunctions;
  if (!host) return;
  for (const [id, fn] of Object.entries(table)) host.associate(id, fn);
}
