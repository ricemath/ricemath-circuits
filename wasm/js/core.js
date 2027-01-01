// core.js of @ricemath/circuits: the marshalling of values over the WebAssembly build of ricemath-circuits.
// Every function takes plain values and gives plain values. No wasm-bindgen: the module calls the exports
// of the wasm file and moves the values through its linear memory. Memory is given back after each call.
const STATUS = [null, "invalid", "length", "overflow", "null", "internal"];
const SERIES = ["E3", "E6", "E12", "E24", "E48", "E96", "E192"];
const COLORS = ["black", "brown", "red", "orange", "yellow", "green", "blue", "violet", "grey", "white", "gold",
  "silver", "none"];
const WARNINGS = ["none", "nearLimit", "outsideCalibration"];
const PAIR_KINDS = ["single", "series", "parallel"];
const DETAIL_SIZE = 132;
const SIZE = { measured: 16, uncertain: 24, astable: 40, impedance: 32, pair: 32, rcolors: 32, ledchoice: 56, wiredrop: 40, dividerchoice: 64 };

/** The error of every function: the kind, the name of the argument and the reason. */
export class CircuitsError extends Error {
  constructor(status, argument, reason) {
    const kind = STATUS[status] ?? "internal";
    super(argument ? `${kind}: ${argument}: ${reason}` : `${kind}: ${reason}`);
    this.name = "CircuitsError";
    this.kind = kind;
    this.argument = argument;
    this.reason = reason;
    this.status = status;
    this.index = undefined;
  }
}

let wasm = null;

/** Starts the adjacent module, or uses supplied bytes or a compiled WebAssembly.Module. */
export async function init(source) {
  if (wasm) return;
  if (source === undefined) {
    const url = new URL("./ricemath_circuits.wasm", import.meta.url);
    if (typeof process !== "undefined" && process.versions?.node) {
      const { readFile } = await import("node:fs/promises");
      source = await readFile(url);
    } else {
      const response = await fetch(url);
      if (!response.ok) throw new Error(`Cannot load ${url}: HTTP ${response.status}`);
      source = await response.arrayBuffer();
    }
  }
  const result = source instanceof WebAssembly.Module
    ? { instance: await WebAssembly.instantiate(source, {}) }
    : await WebAssembly.instantiate(source, {});
  wasm = (result.instance ?? result).exports;
}

/** Bytes of work memory given out and not given back. */
export function liveBytes() {
  return Number(wasm.rm_circuits_wasm_live_bytes());
}

class Frame {
  constructor() {
    this.blocks = [];
  }
  alloc(size) {
    const ptr = wasm.rm_circuits_wasm_alloc(size);
    if (ptr === 0) throw new CircuitsError(3, "memory", "no work memory for this call");
    this.blocks.push([ptr, size]);
    return ptr;
  }
  release() {
    for (const [ptr, size] of this.blocks) wasm.rm_circuits_wasm_free(ptr, size);
    this.blocks = [];
  }
  view() {
    return new DataView(wasm.memory.buffer);
  }
}

function number(value, name) {
  if (typeof value !== "number") throw new CircuitsError(1, name, "must be a number");
  return value;
}

function integer(value, name) {
  if (!Number.isInteger(value)) throw new CircuitsError(1, name, "must be an integer");
  return value;
}

function seriesCode(value, name) {
  const code = SERIES.indexOf(value);
  if (code < 0) throw new CircuitsError(1, name, `must be one of ${SERIES.join(", ")}`);
  return code;
}

function colorCode(value, name) {
  const code = COLORS.indexOf(value);
  if (code < 0) throw new CircuitsError(1, name, `must be one of ${COLORS.join(", ")}`);
  return code;
}

function signed64(value, name) {
  if (typeof value !== "bigint" || value < -(1n << 63n) || value >= (1n << 63n)) {
    throw new CircuitsError(1, name, "must be a bigint in the signed 64-bit range");
  }
  return value;
}

function ratioParts(value, name) {
  const pair = typeof value === "bigint" ? { num: value, den: 1n } : value;
  if (pair === null || typeof pair !== "object") {
    throw new CircuitsError(1, name, "must be a bigint or { num, den } with bigint parts");
  }
  const num = signed64(pair.num, name), den = signed64(pair.den, name);
  if (den === 0n) throw new CircuitsError(1, name, "denominator must not be zero");
  return { num, den };
}

function writeRatio(view, ptr, value, name) {
  const { num, den } = ratioParts(value, name);
  view.setBigInt64(ptr, num, true);
  view.setBigInt64(ptr + 8, den, true);
}

function single(value) {
  if (typeof value === "number") {
    const rounded = Math.fround(value);
    if (Number.isFinite(value) && !Number.isFinite(rounded)) {
      throw new CircuitsError(3, "value", "value is outside the single precision range");
    }
    return rounded;
  }
  if (Array.isArray(value)) return value.map(single);
  if (value !== null && typeof value === "object") {
    return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, single(item)]));
  }
  return value;
}

function measuredIn(frame, value, name) {
  if (value === null || typeof value !== "object") throw new CircuitsError(1, name, "must be { value, stdDev }");
  const ptr = frame.alloc(SIZE.measured);
  const view = frame.view();
  view.setFloat64(ptr, number(value.value, `${name}.value`), true);
  view.setFloat64(ptr + 8, number(value.stdDev, `${name}.stdDev`), true);
  return ptr;
}

function listIn(frame, list, name, width, write) {
  if (list === null || list === undefined || typeof list.length !== "number") {
    throw new CircuitsError(1, name, "must be an array");
  }
  const ptr = frame.alloc(Math.max(1, list.length) * width);
  const view = frame.view();
  for (let i = 0; i < list.length; i += 1) write(view, ptr + i * width, list[i], i);
  return ptr;
}

const f64List = (frame, list, name) =>
  listIn(frame, list, name, 8, (v, p, x) => v.setFloat64(p, number(x, name), true));

/** Writes one input. Returns the C arguments for it. */
function putArg(frame, spec, value) {
  const name = spec.n;
  switch (spec.t) {
    case "f64": return [number(value, name)];
    case "i64": return [signed64(value, name)];
    case "ratio": {
      const ptr = frame.alloc(16);
      writeRatio(frame.view(), ptr, value, name);
      return [ptr];
    }
    case "i64s": case "ratios": {
      const ratios = spec.t === "ratios";
      const ptr = listIn(frame, value, name, ratios ? 16 : 8, (v, p, x) => {
        if (ratios) writeRatio(v, p, x, name);
        else v.setBigInt64(p, signed64(x, name), true);
      });
      return [ptr, value.length];
    }
    case "i32": return [integer(value, name)];
    case "u32": return [integer(value, name)];
    case "usize": return [integer(value, name)];
    case "u64": {
      if (typeof value !== "bigint") throw new CircuitsError(1, name, "must be a bigint");
      return [BigInt.asUintN(64, value)];
    }
    case "series": return [seriesCode(value, name)];
    case "measured": return [measuredIn(frame, value, name)];
    case "f64s": return [f64List(frame, value, name), value.length];
    case "u64s": {
      const ptr = listIn(frame, value, name, 8, (v, p, x) => {
        if (typeof x !== "bigint") throw new CircuitsError(1, name, "must be an array of bigint");
        v.setBigUint64(p, BigInt.asUintN(64, x), true);
      });
      return [ptr, value.length];
    }
    case "colors": {
      const ptr = listIn(frame, value, name, 4, (v, p, x) => v.setInt32(p, colorCode(x, name), true));
      return [ptr, value.length];
    }
    case "measureds": {
      if (!Array.isArray(value)) throw new CircuitsError(1, name, "must be an array");
      const ptr = frame.alloc(Math.max(1, value.length) * SIZE.measured);
      value.forEach((m, i) => {
        if (m === null || typeof m !== "object") throw new CircuitsError(1, name, "must be { value, stdDev } items");
        const view = frame.view();
        view.setFloat64(ptr + i * 16, number(m.value, name), true);
        view.setFloat64(ptr + i * 16 + 8, number(m.stdDev, name), true);
      });
      return [ptr, value.length];
    }
    case "text": {
      if (typeof value !== "string") throw new CircuitsError(1, name, "must be a string");
      const bytes = new TextEncoder().encode(value);
      const ptr = frame.alloc(Math.max(1, bytes.length));
      new Uint8Array(wasm.memory.buffer, ptr, bytes.length).set(bytes);
      return [ptr, bytes.length];
    }
    case "group": {
      if (value === null || typeof value !== "object") {
        throw new CircuitsError(1, name, "must be { values, stdDevs, correlation? }");
      }
      const { values, stdDevs, correlation } = value;
      const out = [f64List(frame, values, "values"), f64List(frame, stdDevs, "stdDevs")];
      out.push(correlation === undefined || correlation === null ? 0 : f64List(frame, correlation, "correlation"));
      return out;
    }
    default: throw new Error(`unknown argument type ${spec.t}`);
  }
}

function readUncertain(view, p) {
  return { value: view.getFloat64(p, true), stdDev: view.getFloat64(p + 8, true),
    warning: WARNINGS[view.getInt32(p + 16, true)] ?? "none" };
}

/** Reads one output. */
function getOut(view, spec, p, count) {
  const f64 = (o) => view.getFloat64(p + o, true);
  switch (spec.t) {
    case "f64": return f64(0);
    case "ratio": return { num: view.getBigInt64(p, true), den: view.getBigInt64(p + 8, true) };
    case "u32": return view.getUint32(p, true);
    case "i32": return view.getInt32(p, true);
    case "bool": return view.getInt32(p, true) !== 0;
    case "u64": return view.getBigUint64(p, true);
    case "measured": return { value: f64(0), stdDev: f64(8) };
    case "uncertain": return readUncertain(view, p);
    case "uncertains": return Array.from({ length: spec.count }, (_, i) => readUncertain(view, p + i * 24));
    case "astable": return { timeHighS: f64(0), timeLowS: f64(8), periodS: f64(16), frequencyHz: f64(24),
      duty: f64(32) };
    case "ledchoice": return { exactOhm: f64(0), resistorOhm: f64(8), realCurrentA: f64(16),
      resistorPowerW: f64(24), ledPowerW: f64(32), supplyPowerW: f64(40), efficiency: f64(48) };
    case "dividerchoice": return { rTop: f64(0), rBottom: f64(8), realVOut: f64(16), errorPercent: f64(24),
      currentA: f64(32), powerTopW: f64(40), powerBottomW: f64(48), sourceResistanceOhm: f64(56) };
    case "wiredrop": return { resistanceOhm: f64(0), dropV: f64(8), dropPercent: f64(16),
      loadVoltageV: f64(24), lossW: f64(32) };
    case "impedance": return { real: f64(0), imag: f64(8), magnitude: f64(16), phaseRad: f64(24) };
    case "pair": return { kind: PAIR_KINDS[view.getInt32(p, true)] ?? "single", first: f64(8), second: f64(16),
      value: f64(24) };
    case "rcolors": return { value: f64(0), tolerancePercent: f64(8),
      tempCoeffPpm: view.getInt32(p + 16, true) === 0 ? null : f64(24) };
    case "f64sOut": return Array.from({ length: count }, (_, i) => view.getFloat64(p + i * 8, true));
    case "colors": return Array.from({ length: count }, (_, i) => COLORS[view.getInt32(p + i * 4, true)] ?? "none");
    default: throw new Error(`unknown output type ${spec.t}`);
  }
}

function outSize(spec, count) {
  switch (spec.t) {
    case "ratio": return 16;
    case "f64": case "u64": return 8;
    case "u32": case "i32": case "bool": return 4;
    case "uncertains": return spec.count * SIZE.uncertain;
    case "f64sOut": return Math.max(1, count) * 8;
    case "colors": return Math.max(1, count) * 4;
    default: return SIZE[spec.t];
  }
}

function fail(view, status, detailPtr) {
  const bytes = new Uint8Array(view.buffer, detailPtr, DETAIL_SIZE);
  const text = (from, to) => {
    const slice = bytes.subarray(from, to);
    const end = slice.indexOf(0);
    return new TextDecoder().decode(end < 0 ? slice : slice.subarray(0, end));
  };
  return new CircuitsError(status, text(4, 36), text(36, 132));
}

/** Copy columns once, retain all row results, then report the first row error. */
function callBatch(frame, sig, given) {
  const output = given[given.length - 1];
  if (!(output instanceof Float64Array)) {
    throw new CircuitsError(1, "out", "must be a Float64Array");
  }
  const cargs = sig.args.slice(0, -1).flatMap((spec, i) => putArg(frame, spec, given[i]));
  const out = frame.alloc(Math.max(1, output.length) * 8);
  const first = frame.alloc(4);
  const detail = frame.alloc(DETAIL_SIZE);
  frame.view().setUint32(first, 0xffffffff, true);
  const status = wasm[sig.sym](...cargs, out, output.length, first, detail);
  const view = frame.view();
  const index = view.getUint32(first, true);
  if (status === 0 || index !== 0xffffffff) {
    for (let i = 0; i < output.length; i += 1) {
      output[i] = view.getFloat64(out + i * 8, true);
    }
  }
  if (status !== 0) {
    const error = fail(view, status, detail);
    error.index = index === 0xffffffff ? null : index;
    throw error;
  }
}

export function call(sig, given) {
  if (!wasm) throw new CircuitsError(5, "init", "call init() before any function");
  if (given.length !== sig.args.length) {
    throw new CircuitsError(2, "arguments", `expected ${sig.args.length} arguments, got ${given.length}`);
  }
  if (sig.form === "f32") {
    const rounded = given.map((value, i) => {
      const type = sig.args[i].t;
      if (type === "f64") return single(number(value, sig.args[i].n));
      if (type === "f64s") return Array.from(value, (x) => single(number(x, sig.args[i].n)));
      return value;
    });
    return single(call(sig.plain, rounded));
  }
  const frame = new Frame();
  try {
    if (sig.batch) return callBatch(frame, sig, given);
    const cargs = [];
    const counts = {};
    sig.args.forEach((spec, i) => {
      counts[spec.n] = given[i];
      cargs.push(...putArg(frame, spec, given[i]));
    });
    const outs = sig.outs.map((spec) => {
      const count = typeof spec.count === "string" ? counts[spec.count] : spec.count;
      if (spec.t === "colors" && (!Number.isInteger(count) || count < 0 || count > 8)) {
        throw new CircuitsError(1, "bands", "must be 3, 4 or 5");
      }
      return { spec, count, ptr: frame.alloc(outSize(spec, count)) };
    });
    const detail = frame.alloc(DETAIL_SIZE);
    const status = wasm[sig.sym](...cargs, ...outs.map((o) => o.ptr), detail);
    const view = frame.view();
    if (status !== 0) throw fail(view, status, detail);
    const values = outs.map((o) => getOut(view, o.spec, o.ptr, o.count));
    if (values.length === 1) return values[0];
    return Object.fromEntries(outs.map((o, i) => [o.spec.n, values[i]]));
  } finally {
    frame.release();
  }
}

export function eSeriesValues(series) {
  if (!wasm) throw new CircuitsError(5, "init", "call init() before any function");
  const frame = new Frame();
  try {
    const code = seriesCode(series, "series");
    const detail = frame.alloc(DETAIL_SIZE);
    const needed = frame.alloc(8);
    const capacity = 192;
    const out = frame.alloc(capacity * 2);
    const status = wasm.rm_circuits_e_series_values(code, out, capacity, needed, detail);
    const view = frame.view();
    if (status !== 0) throw fail(view, status, detail);
    const count = Number(view.getUint32(needed, true));
    return Array.from({ length: count }, (_, i) => view.getUint16(out + i * 2, true));
  } finally {
    frame.release();
  }
}
