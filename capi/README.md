# C library

Use the header `include/ricemath_circuits.h` with the static or shared library.
See [the C interface page](../docs/c-api.md) for build commands and error codes.

## Number types

The plain calls take `double`. The `_f32` calls take `float` and give `float`;
the calculation uses `double` and rounds the result once. A result outside the
range of `float` gives an error. Records with float fields end in `_f32_t`.

A `_ratio` call takes `rm_ratio`, a numerator and denominator of type `int64_t`.
A denominator of zero gives an error. An exact form gives an `rm_ratio` result;
if its reduced numerator or denominator does not fit in `int64_t`, it gives
an overflow error. Other ratio forms give the same output type as the plain
call and round ratios to `double` once. An integer that `double` cannot hold
exactly gives an error in these rounded forms, including a ratio with denominator 1.

The `_i64` calls take `int64_t` and give what `_ratio` gives. They are necessary
because C changes an `int64_t` to `double` with no message, also above 2^53.
An `int32_t` goes into `_i64` with no loss. Lists use a pointer and a length;
number forms accept at most 64 items, using stack work memory. There is no heap allocation.
Output buffers stay unchanged on error. Lists and records keep the calling
pattern of the plain function. Array outputs need the same number of elements.

```c
float single = 0.0f;
rm_ratio ratio = {0, 1};
rm_ratio integer = {0, 1};
rm_circuits_led_resistor_f32(5.0f, 2.0f, 0.02f, &single, NULL);
rm_circuits_led_resistor_ratio((rm_ratio){5, 1}, (rm_ratio){2, 1},
                              (rm_ratio){1, 50}, &ratio, NULL);
rm_circuits_led_resistor_i64(5, 2, 1, &integer, NULL);
printf("%.0f %lld/%lld %lld/%lld\n", (double)single,
       (long long)ratio.num, (long long)ratio.den,
       (long long)integer.num, (long long)integer.den);
/* Output: 150 150/1 3/1 */
```

The following functions have forms omitted by the number-form index.
All other indexed forms are available; the header gives their signatures.

| Function | Forms absent | Reason |
| --- | --- | --- |
| `resistor_from_colors` | f32, ratio, i64 | no real number |
| `resistor_from_mark` | ratio, i64 | no real parameter |
| `capacitor_from_mark` | ratio, i64 | no real parameter |
| `parallel_exact` | f32, ratio, i64 | no real number |
| `e_series_values` | f32, ratio, i64 | no real number |
| `is_e_series` | f32 | uncertain: the result is not a real number; f32: generated boolean wrapper fails clippy let_and_return |
| `series_tolerance_percent` | ratio, i64 | no real parameter |
| `wire_voltage_drop` | f32, ratio, i64 | f32 and ratio: generator does not import the WireCircuit input type |
| `awg_diameter_mm` | ratio, i64 | no real parameter |
| `awg_area_mm2` | ratio, i64 | no real parameter |
