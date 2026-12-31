# Language coverage

Each language folder of this library offers the functions of the C header. A function that a language does not have, and cannot have, is in the table below with its technical reason. A function that is not written yet is in `tools/language_gaps/LANGUAGE.txt` (one file for each language); these lists only becomes shorter.

| language | function | reason |
| --- | --- | --- |

Batch calls use a separate caller-buffer ABI. Rust, C and Python expose it.
The scalar binding contracts below cannot express both output values and a
row error in the same call. Their scalar functions remain available for loops.

| wasm | `*_batch` | The scalar wrapper stops on a C error and discards results; the batch ABI requires retaining caller-owned output and a first-error index. |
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
