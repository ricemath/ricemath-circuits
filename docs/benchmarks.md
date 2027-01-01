# Batch calls and SIMD

Table calculations can spend more time crossing a language boundary for every row
than evaluating a formula. The six calls below let C and Python send columns once.
They cover resistor tables, divider sweeps, filter and resonance tables, LED
operating points and power measurements. Each returns one real number per row.

| Scalar function (batch name adds `_batch`) | Why chosen | SIMD candidate | Reason |
| --- | --- | --- | --- |
| `ohms_law_voltage` | Convert current and resistance columns into voltages. | Yes | The scalar calculation multiplies two inputs. |
| `voltage_divider` | Evaluate component combinations in divider tables. | Yes | Its scalar arithmetic uses addition, multiplication and division. |
| `rc_cutoff_hz` | Compare RC component pairs by their cutoff frequency. | Yes | A fixed sequence of multiplication and division uses a constant factor. |
| `lc_resonance_hz` | Compare LC component pairs by their resonance frequency. | Yes | Multiplication, division and square root form a fixed sequence. |
| `led_resistor` | Calculate resistor choices for LED operating-point tables. | Yes | Subtraction and division form a fixed sequence. |
| `db_from_power_ratio` | Convert measured power-ratio columns to decibels. | No | The scalar formula requires `log10`. |

A candidate means that the arithmetic is suitable for evaluation in lanes. It
does not establish a speed benefit: input checks, error handling, table size and
the target processor also affect the result. No SIMD kernel is provided here.
These batches call the scalar functions in row order. They preserve the scalar
operation order and bits, with no fused multiply-add or reordered sum. Square
root and logarithm remain the scalar functions' `libm` operations.

No throughput or speedup was measured for this page. A future comparison should
measure scalar calls, scalar batches and any SIMD kernel separately, including
the cost of C and Python calls and invalid rows.

Array reductions such as series and parallel resistance already accept a whole
array; they are not row-wise scalar calls in this selection. Functions returning
structures, accepting text or choosing discrete standard parts are also outside
this selection. Other scalar formulas remain available as individual calls.

## Rust

The calls are in `ricemath_circuits::batch`. Pass one `&[f64]` for each scalar
argument and an `&mut [f64]` result slice, all of equal length. Empty slices are
valid. No work memory is allocated. A `BatchError::Length` names the first
mismatched input and leaves every result unchanged. Otherwise all rows are
written. Each invalid row receives `f64::NAN`, valid rows have exactly the scalar
bits, and `BatchError::Element { index, error }` identifies the first invalid row
and its scalar error.

## C

Include `ricemath_circuits_batch.h` from `capi/include/`. Each
`rm_circuits_<name>_batch` takes a pointer and length for every input, then
`out`, `out_len`, `first_error` and optional `detail`. Pointer ranges must be valid,
aligned and small enough to fit in `isize::MAX` bytes. All writable ranges must
be disjoint from each other and from all inputs. Non-null pointers are required
for empty arrays too. The status and detail use the scalar error convention.
On an element error, `first_error` receives the zero-based row index and all rows
are written. On success or a length mismatch it receives `SIZE_MAX`. A length
mismatch leaves output unchanged. Pointer and excessive-length errors leave
`first_error` unchanged.

## Python

Import `<name>_batch` from `pyrmathcircuits`. Pass one one-dimensional buffer of
doubles for each argument and a writable double buffer as `out`. For example,
`ohms_law_voltage_batch(currents, resistances, out=voltages)` accepts
`array.array('d')`, double memoryviews and ctypes double arrays. Inputs may be
read-only or strided. Result buffers may be contiguous, or strided in native
`d` format. Inputs are copied before calling C, so Python input and result
buffers may overlap. Shape errors leave results unchanged. An element error
writes all results and raises `CircuitsBatchError`, whose `index`, `kind`, `name`
and `reason` identify the first invalid row. Each call returns `None` on success.

## JavaScript

The WebAssembly package exports the same six calls with camel-case names, such
as `ohmsLawVoltageBatch(currents, resistances, out)`. Inputs are numeric arrays
or typed arrays; `out` must be a `Float64Array`. Each call returns `undefined`
on success. Invalid rows receive NaN, and `CircuitsError.index` gives the first
invalid row after all results are written. Length errors leave `out` unchanged
and set the index to `null`. Inputs are copied first, so they may overlap `out`.
Work memory is released on success and on errors.

## Checks

`tests/batch.rs` compares all six Rust batches against the scalar bits at lengths
0, 1, 63, 64, 65 and 200, including invalid rows and length errors. Its
`benchmark_page_explains_each_batch_and_simd_decision` test checks that each
chosen batch has a selection reason, a SIMD decision and a reason for that
decision in this page. `capi/tests/batch.rs`, `capi/tests/python_batch.rs` and
`wasm/js/test/batch.mjs` check the language boundaries with generated scalar
fixtures. The project gate runs these checks; a successful gate ends with
`GATE GREEN`.
