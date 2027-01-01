//! Run the Python buffer ABI against the generated scalar fixtures.
use core::error::Error;
use std::path::Path;
use std::process::Command;

#[test]
fn python_double_buffers() -> Result<(), Box<dyn Error>> {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .ok_or("repository")?;
    // Cargo reports the current cdylib path, including custom target/profile layouts.
    // Building it here also makes this test work before any separate library build.
    let build = Command::new("nice")
        .args(["-n", "10"])
        .arg(env!("CARGO"))
        .args([
            "build",
            "--offline",
            "--locked",
            "-j",
            "2",
            "-p",
            "ricemath-circuits-capi",
            "--lib",
            "--message-format=json",
        ])
        .current_dir(root)
        .output()?;
    assert!(
        build.status.success(),
        "shared library build failed: {}",
        String::from_utf8_lossy(&build.stderr)
    );
    let result = Command::new("python3")
        .arg("-I")
        .arg("-c")
        .arg(PYTHON_BATCH)
        .arg(String::from_utf8(build.stdout)?)
        .current_dir(root)
        .output()?;
    assert!(
        result.status.success(),
        "{}{}",
        String::from_utf8_lossy(&result.stdout),
        String::from_utf8_lossy(&result.stderr)
    );
    Ok(())
}

const PYTHON_BATCH: &str = r"
import array, ctypes, json, math, os, pathlib, struct, sys
artifacts = [json.loads(line) for line in sys.argv[1].splitlines()]
libraries = [pathlib.Path(filename)
             for artifact in artifacts
             if artifact.get('reason') == 'compiler-artifact'
             and artifact['target']['name'] == 'ricemath_circuits_capi'
             for filename in artifact['filenames']
             if pathlib.Path(filename).suffix in ('.so', '.dylib', '.dll')]
assert len(libraries) == 1 and libraries[0].is_file(), libraries
os.environ['RICEMATH_CIRCUITS_LIB'] = str(libraries[0])
sys.path.insert(0, str(pathlib.Path.cwd() / 'python'))
import pyrmathcircuits as api
from pyrmathcircuits._batch import __all__ as names
from pyrmathcircuits._functions import __all__ as scalar_names

assert api.__all__ == scalar_names + names + [
    'CircuitsBatchError', 'CircuitsError', 'CircuitsOverflowError', '__version__',
    'e_series_above_iter', 'e_series_below_iter',
]
assert all(hasattr(api, name) for name in api.__all__)

bits = lambda value: struct.pack('d', value)
for batch_name in names:
    name = batch_name.removesuffix('_batch')
    scalar, batch = getattr(api, name), getattr(api, batch_name)
    rows = []
    for path in pathlib.Path('tests/data').glob('*.tsv'):
        for line in path.read_text().splitlines():
            parts = line.split('\t')
            if len(parts) >= 4 and parts[:2] == ['fn', name]:
                rows.append([float(value) for value in parts[2].split()])
    assert rows, name
    for length in (0, 1, 63, 64, 65, 200):
        columns = [array.array('d', (rows[i % len(rows)][j] for i in range(length)))
                   for j in range(len(rows[0]))]
        expected = [scalar(*row) for row in zip(*columns)]
        # Native, read-only, ctypes and strided input buffers.
        variants = [columns, [memoryview(c).toreadonly() for c in columns],
                    [(ctypes.c_double * length)(*c) for c in columns],
                    [memoryview(array.array('d', (v for x in c for v in (x,x))))[::2]
                     for c in columns]]
        for inputs in variants:
            out = array.array('d', [math.nan] * length)
            assert batch(*inputs, out=out) is None
            assert list(map(bits, out)) == list(map(bits, expected)), name
        store = array.array('d', [math.inf] * (2 * length))
        batch(*columns, out=memoryview(store)[::2])
        assert list(map(bits, store[::2])) == list(map(bits, expected))
        assert all(v == math.inf for v in store[1::2])
        out = (ctypes.c_double * length)()
        batch(*columns, out=out)
        assert list(map(bits, out)) == list(map(bits, expected))
        for j in range(len(columns)):
            for wrong in (length + 1, max(0, length - 1)):
                if wrong == length: continue
                inputs = list(columns)
                inputs[j] = array.array('d', [math.inf] * wrong)
                out = array.array('d', [math.inf] * length)
                try: batch(*inputs, out=out)
                except api.CircuitsError as error: assert error.kind == 'length'
                else: raise AssertionError('length accepted')
                assert all(v == math.inf for v in out)
        if not length: continue
        for j in range(len(columns)):
            for bad in (math.nan, math.inf, -sys.float_info.max):
                inputs = [array.array('d', c) for c in columns]
                inputs[j][length // 2] = bad
                out = array.array('d', [math.inf] * length)
                error = None
                try: batch(*inputs, out=out)
                except api.CircuitsBatchError as caught: error = caught
                first = None
                for i, row in enumerate(zip(*inputs)):
                    try: value = scalar(*row)
                    except api.CircuitsError as scalar_error:
                        if first is None:
                            first = i
                            assert error is not None
                            assert (error.kind, error.name, error.reason) == (
                                scalar_error.kind, scalar_error.name, scalar_error.reason)
                        assert math.isnan(out[i])
                    else: assert bits(out[i]) == bits(value)
                assert (error.index if error is not None else None) == first
        overlap = array.array('d', columns[0])
        batch(overlap, *columns[1:], out=overlap)
        assert list(map(bits, overlap)) == list(map(bits, expected))
        try: batch(*columns, out=memoryview(columns[0]).toreadonly())
        except TypeError: pass
        else: raise AssertionError('read-only output accepted')
print('six Python batches: buffers, bits, row errors and length errors passed')
";
