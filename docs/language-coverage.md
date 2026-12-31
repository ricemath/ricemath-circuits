# Language coverage

Each language folder of this library offers the functions of the C header. A function that a language does not have, and cannot have, is in the table below with its technical reason. A function that is not written yet is in `tools/language_gaps/LANGUAGE.txt` (one file for each language); these lists only becomes shorter.

| language | function | reason |
| --- | --- | --- |
| excel | parallel_exact | Excel numeric cells cannot preserve all u64 integers above 2^53; the wrapper has no exact integer range input. |
| excel | wire_voltage_drop_u | The cell wrapper accepts numeric scalars and ranges, not Measured input records containing a value and standard deviation. |
