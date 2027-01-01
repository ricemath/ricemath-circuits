// Type check of the declared API: this file must compile with `tsc -p wasm/js`.
import { CircuitsError, init, load, liveBytes, rcCutoffHz, bandwidthHzU, parallelExact, resistorBestPair,
  resistorColorCode, timer555Astable, adcVoltagePropagate, eSeriesValues, isESeries,
  ohmsLawVoltageBatch, voltageDividerBatch, rcCutoffHzBatch, lcResonanceHzBatch,
  ledResistorBatch, dbFromPowerRatioBatch } from "../index.js";
import type { Series, Uncertain } from "../index.js";

const series: Series = "E12";
const cutoff: number = rcCutoffHz(1000, 1e-7);
const unc: Uncertain = bandwidthHzU({ value: 1, stdDev: 0 }, { value: 2, stdDev: 0 });
const exact: { numerator: bigint; denominator: bigint } = parallelExact([6n, 3n]);
const pair = resistorBestPair(1234, series);
const kind: "single" | "series" | "parallel" = pair.kind;
const colors: string[] = resistorColorCode(4700, 5, 4);
const duty: number = timer555Astable(1, 2, 3).duty;
const grad: number[] = adcVoltagePropagate(1, 12, { values: [3.3], stdDevs: [0.01] }).gradient;
const values: number[] = eSeriesValues("E6");
const flag: boolean = isESeries(4700, series);
const bytes: number = liveBytes();
const ready: Promise<void> = init();
const loaded: Promise<void> = load();
const fromBytes: Promise<void> = load(new Uint8Array());
// @ts-expect-error a series is a name, not a number
resistorBestPair(1234, 12);
// @ts-expect-error an integer above 2^53 is a bigint
parallelExact([1, 2]);
try {
  rcCutoffHz(-1, 1);
} catch (error) {
  if (error instanceof CircuitsError) {
    const text: string = error.kind + error.argument + error.reason;
    void text;
  }
}
void [cutoff, unc, exact, kind, colors, duty, grad, values, flag, bytes, ready];

const column = new Float64Array();
const batchResults: void[] = [
  ohmsLawVoltageBatch(column, column, column),
  voltageDividerBatch(column, column, column, column),
  rcCutoffHzBatch(column, column, column),
  lcResonanceHzBatch(column, column, column),
  ledResistorBatch(column, column, column, column),
  dbFromPowerRatioBatch(column, column),
];
// @ts-expect-error batch results need a writable double buffer
rcCutoffHzBatch(column, column, []);
void batchResults;
// Number-form inputs and exact outputs retain their public types.
import { identityF32, identityRatio, identityI64, rcCutoffHzRatio, seriesRatio,
  type Ratio, type RatioInput } from "../index.js";
const fraction: RatioInput = { num: 1n, den: 2n };
const singleValue: number = identityF32(2);
const ratioValue: Ratio = identityRatio(fraction);
const integerValue: Ratio = identityI64(2n);
const roundedValue: number = rcCutoffHzRatio(1000n, fraction);
const listValue: number = seriesRatio([1n, fraction]);
// @ts-expect-error ratio inputs use bigint parts
identityRatio({ num: 1, den: 2 });
// @ts-expect-error plain numbers are not exact inputs
identityRatio(2);
// @ts-expect-error I64 accepts only bigint
identityI64(fraction);
void [singleValue, ratioValue, integerValue, roundedValue, listValue];
