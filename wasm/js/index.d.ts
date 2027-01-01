// index.d.ts: types of @ricemath/circuits. Written by tools/gen_wasm.py. Do not edit by hand.

export type Series = "E3" | "E6" | "E12" | "E24" | "E48" | "E96" | "E192";
export type Color =
  | "black" | "brown" | "red" | "orange" | "yellow" | "green" | "blue" | "violet" | "grey" | "white"
  | "gold" | "silver" | "none";
export type ErrorKind = "invalid" | "length" | "overflow" | "null" | "internal";

/** A value with its standard deviation. */
export interface Measured { value: number; stdDev: number }
/** A result with its standard deviation and a warning. */
export interface Uncertain { value: number; stdDev: number; warning: "none" | "nearLimit" | "outsideCalibration" }
/** Inputs of a `...Propagate` function: values, standard deviations and an optional row-by-row correlation matrix. */
export interface PropagateInput {
  values: ArrayLike<number>;
  stdDevs: ArrayLike<number>;
  correlation?: ArrayLike<number> | null;
}
export interface Astable555 { timeHighS: number; timeLowS: number; periodS: number; frequencyHz: number; duty: number }
/** The answer of `ledResistorFromESeries`. */
export interface LedResistorChoice { exactOhm: number; resistorOhm: number; realCurrentA: number; resistorPowerW: number; ledPowerW: number; supplyPowerW: number; efficiency: number }
/** The answer of `wireVoltageDrop`. */
export interface DividerChoice { rTop: number; rBottom: number; realVOut: number; errorPercent: number; currentA: number; powerTopW: number; powerBottomW: number; sourceResistanceOhm: number }
export interface WireVoltageDrop { resistanceOhm: number; dropV: number; dropPercent: number; loadVoltageV: number; lossW: number }
export interface Impedance { real: number; imag: number; magnitude: number; phaseRad: number }
export interface ResistorPair { kind: "single" | "series" | "parallel"; first: number; second: number; value: number }
export interface ResistorColors { value: number; tolerancePercent: number; tempCoeffPpm: number | null }

/** The error of every function: the kind, the name of the argument and the reason. */
export class CircuitsError extends Error {
  readonly kind: ErrorKind;
  readonly argument: string;
  readonly reason: string;
  readonly status: number;
  /** First invalid row for a batch call, or null for a batch shape error. */
  readonly index?: number | null;
}

/** The wasm file of the package, as bytes. */
export type WasmSource = BufferSource | WebAssembly.Module;

/** Starts the adjacent module, or uses supplied bytes or a compiled WebAssembly.Module. */
export function init(source?: WasmSource): Promise<void>;
/** Alias of init. Call once before the functions. */
export { init as load };
/** Bytes of work memory given out and not given back. Zero between calls. */
export function liveBytes(): number;

export function adcCode(vIn: number, vRef: number, bits: number): number;
export function adcVoltage(code: number, vRef: number, bits: number): number;
export function adcVoltagePropagate(code: number, bits: number, input: PropagateInput): { result: Uncertain; gradient: number[] };
export function adcVoltageU(code: number, vRef: Measured, bits: number): Uncertain;
export function amplitudeRatioFromDb(db: number): number;
export function amplitudeRatioFromDbPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function amplitudeRatioFromDbU(db: Measured): Uncertain;
export function awgAreaMm2(gauge: number): number;
export function awgDiameterMm(gauge: number): number;
export function awgFromDiameterMm(diameterMm: number): number;
export function awgFromDiameterMmPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function awgFromDiameterMmU(diameterMm: Measured): Uncertain;
export function bandwidthHz(centerHz: number, q: number): number;
export function bandwidthHzPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function bandwidthHzU(centerHz: Measured, q: Measured): Uncertain;
export function batteryLifeH(capacityAh: number, currentA: number): number;
export function batteryLifeHPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function batteryLifeHU(capacityAh: Measured, currentA: Measured): Uncertain;
export function capacitorEnergyJ(capacitanceF: number, voltage: number): number;
export function capacitorEnergyJPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function capacitorEnergyJU(capacitanceF: Measured, voltage: Measured): Uncertain;
export function capacitorFromMark(text: string): number;
export function capacitorsParallel(values: ArrayLike<number>): number;
export function capacitorsParallelU(values: Measured[]): Uncertain;
export function capacitorsSeries(values: ArrayLike<number>): number;
export function capacitorsSeriesU(values: Measured[]): Uncertain;
export function currentDivider(iIn: number, rBranch: number, rOther: number): number;
export function currentDividerPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function currentDividerU(iIn: Measured, rBranch: Measured, rOther: Measured): Uncertain;
export function dbFromAmplitudeRatio(ratio: number): number;
export function dbFromAmplitudeRatioPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function dbFromAmplitudeRatioU(ratio: Measured): Uncertain;
export function dbFromPowerRatio(ratio: number): number;
export function dbFromPowerRatioBatch(ratio: ArrayLike<number>, out: Float64Array): void;
export function dbFromPowerRatioPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function dbFromPowerRatioU(ratio: Measured): Uncertain;
export function dbmFromWatt(watt: number): number;
export function dbmFromWattPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function dbmFromWattU(watt: Measured): Uncertain;
export function deltaToWye(rAb: number, rBc: number, rCa: number): number[];
export function deltaToWyePropagate(input: PropagateInput): { result: Uncertain[]; jacobian: number[] };
export function deltaToWyeU(rAb: Measured, rBc: Measured, rCa: Measured): Uncertain[];
export function dividerBestPair(ratio: number, series: Series, totalMin: number, totalMax: number): { top: number; bottom: number };
export function dividerFromESeries(vIn: number, vOut: number, series: Series, totalMin: number, totalMax: number): DividerChoice;
export function eSeriesAbove(value: number, series: Series): number;
export function eSeriesAbovePropagate(series: Series, input: PropagateInput): { result: Uncertain; gradient: number[] };
export function eSeriesAboveU(value: Measured, series: Series): Uncertain;
export function eSeriesBelow(value: number, series: Series): number;
export function eSeriesBelowPropagate(series: Series, input: PropagateInput): { result: Uncertain; gradient: number[] };
export function eSeriesBelowU(value: Measured, series: Series): Uncertain;
export function eSeriesValues(series: Series): number[];
export function identity(value: number): number;
export function impedanceRlcParallel(frequencyHz: number, r: number, inductanceH: number, capacitanceF: number): Impedance;
export function impedanceRlcParallelPropagate(input: PropagateInput): { result: Uncertain[]; jacobian: number[] };
export function impedanceRlcParallelU(frequencyHz: Measured, r: Measured, inductanceH: Measured, capacitanceF: Measured): Uncertain[];
export function impedanceRlcSeries(frequencyHz: number, r: number, inductanceH: number, capacitanceF: number): Impedance;
export function impedanceRlcSeriesPropagate(input: PropagateInput): { result: Uncertain[]; jacobian: number[] };
export function impedanceRlcSeriesU(frequencyHz: Measured, r: Measured, inductanceH: Measured, capacitanceF: Measured): Uncertain[];
export function inductorEnergyJ(inductanceH: number, current: number): number;
export function inductorEnergyJPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function inductorEnergyJU(inductanceH: Measured, current: Measured): Uncertain;
export function isESeries(value: number, series: Series): boolean;
export function lcResonanceHz(inductanceH: number, capacitanceF: number): number;
export function lcResonanceHzBatch(inductanceH: ArrayLike<number>, capacitanceF: ArrayLike<number>, out: Float64Array): void;
export function lcResonanceHzPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function lcResonanceHzU(inductanceH: Measured, capacitanceF: Measured): Uncertain;
export function ledResistor(vSupply: number, vForward: number, currentA: number): number;
export function ledResistorBatch(vSupply: ArrayLike<number>, vForward: ArrayLike<number>, currentA: ArrayLike<number>, out: Float64Array): void;
export function ledResistorFromESeries(vSupply: number, vForward: number, currentA: number, ledsInSeries: number, series: Series): LedResistorChoice;
export function ledResistorPowerW(vSupply: number, vForward: number, currentA: number): number;
export function ledResistorPowerWPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function ledResistorPowerWU(vSupply: Measured, vForward: Measured, currentA: Measured): Uncertain;
export function ledResistorPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function ledResistorU(vSupply: Measured, vForward: Measured, currentA: Measured): Uncertain;
export function nearestESeries(value: number, series: Series): number;
export function nearestESeriesPropagate(series: Series, input: PropagateInput): { result: Uncertain; gradient: number[] };
export function nearestESeriesU(value: Measured, series: Series): Uncertain;
export function ohmsLawCurrent(voltage: number, resistance: number): number;
export function ohmsLawCurrentPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function ohmsLawCurrentU(voltage: Measured, resistance: Measured): Uncertain;
export function ohmsLawResistance(voltage: number, current: number): number;
export function ohmsLawResistancePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function ohmsLawResistanceU(voltage: Measured, current: Measured): Uncertain;
export function ohmsLawVoltage(current: number, resistance: number): number;
export function ohmsLawVoltageBatch(current: ArrayLike<number>, resistance: ArrayLike<number>, out: Float64Array): void;
export function ohmsLawVoltagePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function ohmsLawVoltageU(current: Measured, resistance: Measured): Uncertain;
export function opampBandwidthHz(gainBandwidthHz: number, noiseGain: number): number;
export function opampBandwidthHzPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function opampBandwidthHzU(gainBandwidthHz: Measured, noiseGain: Measured): Uncertain;
export function opampGainInverting(rF: number, rIn: number): number;
export function opampGainInvertingPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function opampGainInvertingU(rF: Measured, rIn: Measured): Uncertain;
export function opampGainNoninverting(rF: number, rG: number): number;
export function opampGainNoninvertingPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function opampGainNoninvertingU(rF: Measured, rG: Measured): Uncertain;
export function opampOutputDifference(gain: number, vPlus: number, vMinus: number): number;
export function opampOutputDifferencePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function opampOutputDifferenceU(gain: Measured, vPlus: Measured, vMinus: Measured): Uncertain;
export function parallel(values: ArrayLike<number>): number;
export function parallelExact(values: ArrayLike<bigint>): { numerator: bigint; denominator: bigint };
export function parallelU(values: Measured[]): Uncertain;
export function powerFromCurrent(current: number, resistance: number): number;
export function powerFromCurrentPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function powerFromCurrentU(current: Measured, resistance: Measured): Uncertain;
export function powerFromVoltage(voltage: number, resistance: number): number;
export function powerFromVoltagePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function powerFromVoltageU(voltage: Measured, resistance: Measured): Uncertain;
export function powerRatioFromDb(db: number): number;
export function powerRatioFromDbPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function powerRatioFromDbU(db: Measured): Uncertain;
export function qualityFactorParallel(r: number, inductanceH: number, capacitanceF: number): number;
export function qualityFactorParallelPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function qualityFactorParallelU(r: Measured, inductanceH: Measured, capacitanceF: Measured): Uncertain;
export function qualityFactorSeries(r: number, inductanceH: number, capacitanceF: number): number;
export function qualityFactorSeriesPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function qualityFactorSeriesU(r: Measured, inductanceH: Measured, capacitanceF: Measured): Uncertain;
export function rcChargeVoltage(vIn: number, r: number, c: number, timeS: number): number;
export function rcChargeVoltagePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcChargeVoltageU(vIn: Measured, r: Measured, c: Measured, timeS: Measured): Uncertain;
export function rcCutoffHz(r: number, c: number): number;
export function rcCutoffHzBatch(r: ArrayLike<number>, c: ArrayLike<number>, out: Float64Array): void;
export function rcCutoffHzPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcCutoffHzU(r: Measured, c: Measured): Uncertain;
export function rcDischargeVoltage(vStart: number, r: number, c: number, timeS: number): number;
export function rcDischargeVoltagePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcDischargeVoltageU(vStart: Measured, r: Measured, c: Measured, timeS: Measured): Uncertain;
export function rcHighpassGain(frequencyHz: number, r: number, c: number): number;
export function rcHighpassGainPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcHighpassGainU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain;
export function rcHighpassPhaseRad(frequencyHz: number, r: number, c: number): number;
export function rcHighpassPhaseRadPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcHighpassPhaseRadU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain;
export function rcLowpassGain(frequencyHz: number, r: number, c: number): number;
export function rcLowpassGainPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcLowpassGainU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain;
export function rcLowpassPhaseRad(frequencyHz: number, r: number, c: number): number;
export function rcLowpassPhaseRadPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcLowpassPhaseRadU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain;
export function rcPairForCutoff(frequencyHz: number, series: Series, cMinF: number, cMaxF: number): { r: number; c: number };
export function rcTimeConstant(r: number, c: number): number;
export function rcTimeConstantPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcTimeConstantU(r: Measured, c: Measured): Uncertain;
export function rcTimeToVoltage(vIn: number, r: number, c: number, vTarget: number): number;
export function rcTimeToVoltagePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rcTimeToVoltageU(vIn: Measured, r: Measured, c: Measured, vTarget: Measured): Uncertain;
export function reactanceCapacitor(frequencyHz: number, capacitanceF: number): number;
export function reactanceCapacitorPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function reactanceCapacitorU(frequencyHz: Measured, capacitanceF: Measured): Uncertain;
export function reactanceInductor(frequencyHz: number, inductanceH: number): number;
export function reactanceInductorPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function reactanceInductorU(frequencyHz: Measured, inductanceH: Measured): Uncertain;
export function resistorBestPair(value: number, series: Series): ResistorPair;
export function resistorColorCode(value: number, tolerancePercent: number, bands: number): Color[];
export function resistorColorCodePropagate(tolerancePercent: number, bands: number, input: PropagateInput): { colors: Color[]; result: Uncertain; gradient: number[] };
export function resistorColorCodeU(value: Measured, tolerancePercent: number, bands: number): { colors: Color[]; result: Uncertain };
export function resistorFromColors(bands: Color[]): ResistorColors;
export function resistorFromMark(text: string): number;
export function rlCutoffHz(r: number, inductanceH: number): number;
export function rlCutoffHzPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rlCutoffHzU(r: Measured, inductanceH: Measured): Uncertain;
export function rlTimeConstant(inductanceH: number, r: number): number;
export function rlTimeConstantPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function rlTimeConstantU(inductanceH: Measured, r: Measured): Uncertain;
export function series(values: ArrayLike<number>): number;
export function seriesTolerancePercent(series: Series): number;
export function seriesU(values: Measured[]): Uncertain;
export function timer555Astable(ra: number, rb: number, c: number): Astable555;
export function timer555AstablePropagate(input: PropagateInput): { result: Uncertain[]; jacobian: number[] };
export function timer555AstableU(ra: Measured, rb: Measured, c: Measured): Uncertain[];
export function timer555Monostable(r: number, c: number): number;
export function timer555MonostablePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function timer555MonostableU(r: Measured, c: Measured): Uncertain;
export function timer555Parts(frequencyHz: number, duty: number, series: Series, c: number): { ra: number; rb: number };
export function tolerance(value: number, percent: number): Measured;
export function voltageDivider(vIn: number, rTop: number, rBottom: number): number;
export function voltageDividerBatch(vIn: ArrayLike<number>, rTop: ArrayLike<number>, rBottom: ArrayLike<number>, out: Float64Array): void;
export function voltageDividerLoaded(vIn: number, rTop: number, rBottom: number, rLoad: number): number;
export function voltageDividerLoadedPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function voltageDividerLoadedU(vIn: Measured, rTop: Measured, rBottom: Measured, rLoad: Measured): Uncertain;
export function voltageDividerPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function voltageDividerU(vIn: Measured, rTop: Measured, rBottom: Measured): Uncertain;
export function wattFromDbm(dbm: number): number;
export function wattFromDbmPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function wattFromDbmU(dbm: Measured): Uncertain;
export function wheatstoneUnknown(r1: number, r2: number, r3: number): number;
export function wheatstoneUnknownPropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function wheatstoneUnknownU(r1: Measured, r2: Measured, r3: Measured): Uncertain;
export function wheatstoneVoltage(vIn: number, r1: number, r2: number, r3: number, r4: number): number;
export function wheatstoneVoltagePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function wheatstoneVoltageU(vIn: Measured, r1: Measured, r2: Measured, r3: Measured, r4: Measured): Uncertain;
export function wireResistance(lengthM: number, areaM2: number, resistivityOhmM: number): number;
export function wireResistancePropagate(input: PropagateInput): { result: Uncertain; gradient: number[] };
export function wireResistanceU(lengthM: Measured, areaM2: Measured, resistivityOhmM: Measured): Uncertain;
export function wireVoltageDrop(currentA: number, lengthM: number, areaMm2: number, resistivityOhmM: number, vSupply: number, circuit: number): WireVoltageDrop;
export function wireVoltageDropU(currentA: Measured, lengthM: Measured, areaMm2: Measured, resistivityOhmM: Measured, vSupply: Measured, circuit: number): Uncertain;
export function wyeToDelta(rA: number, rB: number, rC: number): number[];
export function wyeToDeltaPropagate(input: PropagateInput): { result: Uncertain[]; jacobian: number[] };
export function wyeToDeltaU(rA: Measured, rB: Measured, rC: Measured): Uncertain[];
