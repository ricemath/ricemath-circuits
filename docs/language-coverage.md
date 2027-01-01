# Language coverage

Each language folder of this library offers the functions of the C header. A function that a language does not have, and cannot have, is in the table below with its technical reason. A function that is not written yet is in `tools/language_gaps/LANGUAGE.txt` (one file for each language); these lists only becomes shorter.

Batch calls use a separate caller-buffer ABI. Rust, C, Python and JavaScript expose it.
The scalar binding contracts below cannot express both output values and a
row error in the same call. Their scalar functions remain available for loops.

| language | function | reason |
| --- | --- | --- |
<<<<<<< HEAD
| ada | `*_batch` | The native scalar API returns a value or an error; caller-owned output with a row error requires a distinct slice interface. |
| cobol | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| csharp | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| excel | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| excel-xll | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| fortran | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| go | `*_batch` | The native scalar API returns a value or an error; caller-owned output with a row error requires a distinct slice interface. |
| java | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| matlab | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| perl | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
| r | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
=======
| wasm | *_f32 | the forms of this language come with its own task |
| wasm | *_ratio | the forms of this language come with its own task |
| wasm | *_i64 | the forms of this language come with its own task |
| python | *_f32 | the forms of this language come with its own task |
| python | *_ratio | the forms of this language come with its own task |
| python | *_i64 | the forms of this language come with its own task |
| go | *_f32 | the forms of this language come with its own task |
| go | *_ratio | the forms of this language come with its own task |
| go | *_i64 | the forms of this language come with its own task |
| ada | *_f32 | the forms of this language come with its own task |
| ada | *_ratio | the forms of this language come with its own task |
| ada | *_i64 | the forms of this language come with its own task |
| r | *_f32 | the forms of this language come with its own task |
| r | *_ratio | the forms of this language come with its own task |
| r | *_i64 | the forms of this language come with its own task |
| java | *_f32 | the forms of this language come with its own task |
| java | *_ratio | the forms of this language come with its own task |
| java | *_i64 | the forms of this language come with its own task |
| csharp | *_f32 | the forms of this language come with its own task |
| csharp | *_ratio | the forms of this language come with its own task |
| csharp | *_i64 | the forms of this language come with its own task |
| fortran | *_f32 | the forms of this language come with its own task |
| fortran | *_ratio | the forms of this language come with its own task |
| fortran | *_i64 | the forms of this language come with its own task |
| cobol | *_f32 | the forms of this language come with its own task |
| cobol | *_ratio | the forms of this language come with its own task |
| cobol | *_i64 | the forms of this language come with its own task |
| perl | *_f32 | the forms of this language come with its own task |
| perl | *_ratio | the forms of this language come with its own task |
| perl | *_i64 | the forms of this language come with its own task |
| matlab | *_f32 | the forms of this language come with its own task |
| matlab | *_ratio | the forms of this language come with its own task |
| matlab | *_i64 | the forms of this language come with its own task |
| excel | *_f32 | the forms of this language come with its own task |
| excel | *_ratio | the forms of this language come with its own task |
| excel | *_i64 | the forms of this language come with its own task |
| excel-xll | *_f32 | the forms of this language come with its own task |
| excel-xll | *_ratio | the forms of this language come with its own task |
| excel-xll | *_i64 | the forms of this language come with its own task |
>>>>>>> c609144d41544d1bb1556d9bca76d164feef0a8e
| excel | parallel_exact | Excel numeric cells cannot preserve all u64 integers above 2^53; the wrapper has no exact integer range input. |
| excel | wire_voltage_drop_u | The cell wrapper accepts numeric scalars and ranges, not Measured input records containing a value and standard deviation. |
| excel-xll | adc_voltage_propagate | Requires correlation arrays and returns uncertainty and gradient outputs; this scalar XLL has no array or record handling. |
| excel-xll | adc_voltage_u | Returns a value, standard deviation and warning record; this scalar XLL has no record result handling. |
| excel-xll | capacitors_parallel | Takes a list of capacitances; this scalar XLL has no range input handling. |
| excel-xll | capacitors_parallel_u | Takes a list of measured capacitances and returns uncertainty fields; this scalar XLL has no range or record handling. |
| excel-xll | capacitors_series | Takes a list of capacitances; this scalar XLL has no range input handling. |
| excel-xll | capacitors_series_u | Takes a list of measured capacitances and returns uncertainty fields; this scalar XLL has no range or record handling. |
| excel-xll | delta_to_wye | Returns three resistances; this scalar XLL has no array result handling. |
| excel-xll | delta_to_wye_propagate | Requires correlation arrays and returns uncertainty records and a Jacobian for three resistances; this scalar XLL has no array or record handling. |
| excel-xll | delta_to_wye_u | Returns uncertainty records for three resistances; this scalar XLL has no array or record result handling. |
| excel-xll | divider_best_pair | Returns two resistor values; this scalar XLL has no pair result handling. |
| excel-xll | divider_from_e_series | Returns a divider choice record with resistor, voltage, current and power fields; this scalar XLL has no record result handling. |
| excel-xll | e_series_values | Returns a list of standard values; this scalar XLL has no array result handling. |
| excel-xll | impedance_rlc_parallel | Returns real, imaginary, magnitude and phase fields; this scalar XLL has no record result handling. |
| excel-xll | impedance_rlc_parallel_propagate | Requires correlation arrays and returns uncertainty records and a Jacobian for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record handling. |
| excel-xll | impedance_rlc_parallel_u | Returns uncertainty records for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record result handling. |
| excel-xll | impedance_rlc_series | Returns real, imaginary, magnitude and phase fields; this scalar XLL has no record result handling. |
| excel-xll | impedance_rlc_series_propagate | Requires correlation arrays and returns uncertainty records and a Jacobian for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record handling. |
| excel-xll | impedance_rlc_series_u | Returns uncertainty records for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record result handling. |
| excel-xll | led_resistor_from_e_series | Returns an LED resistor choice record with resistor, current, power and efficiency fields; this scalar XLL has no record result handling. |
| excel-xll | parallel_exact | Takes a list of uint64 resistances and returns a numerator and denominator; this scalar XLL has no range or fraction result handling, and Excel numbers cannot preserve all uint64 integers. |
| excel-xll | rc_pair_for_cutoff | Returns a resistor and capacitor pair; this scalar XLL has no pair result handling. |
| excel-xll | resistor_best_pair | Returns a record with the pair kind and three values; this scalar XLL has no record result handling. |
| excel-xll | resistor_color_code | Returns a list of colour bands; this scalar XLL has no array result handling. |
| excel-xll | resistor_color_code_propagate | Requires correlation arrays and returns colour bands, uncertainty and gradient outputs; this scalar XLL has no array or record handling. |
| excel-xll | resistor_color_code_u | Returns a list of colour bands and an uncertainty record; this scalar XLL has no array or record result handling. |
| excel-xll | resistor_from_colors | Takes a list of colour bands and returns resistance, tolerance and temperature coefficient fields; this scalar XLL has no range or record handling. |
| excel-xll | timer_555_astable | Returns five timing values; this scalar XLL has no record result handling. |
| excel-xll | timer_555_astable_propagate | Requires correlation arrays and returns uncertainty records and a Jacobian for five timing values; this scalar XLL has no array or record handling. |
| excel-xll | timer_555_astable_u | Returns uncertainty records for five timing values; this scalar XLL has no array or record result handling. |
| excel-xll | timer_555_parts | Returns two resistor values; this scalar XLL has no pair result handling. |
| excel-xll | wire_voltage_drop | Returns resistance, voltage drop, drop percent, load voltage and power loss fields; this scalar XLL has no record result handling. |
| excel-xll | wire_voltage_drop_u | Returns five uncertainty records; this scalar XLL has no array or record result handling. |
| excel-xll | wye_to_delta | Returns three resistances; this scalar XLL has no array result handling. |
| excel-xll | wye_to_delta_propagate | Requires correlation arrays and returns uncertainty records and a Jacobian for three resistances; this scalar XLL has no array or record handling. |
| excel-xll | wye_to_delta_u | Returns uncertainty records for three resistances; this scalar XLL has no array or record result handling. |
