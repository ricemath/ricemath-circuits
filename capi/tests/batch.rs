//! Exercise the exported C ABI against the scalar definition.
use ricemath_circuits as rc;
use ricemath_circuits_capi as capi;

macro_rules! check {
    ($name:ident, $scalar:ident, $export:ident, [$($arg:ident),+], $n:expr) => {
        #[test]
        fn $name() -> Result<(), Box<dyn core::error::Error>> {
            let source = [include_str!("../../tests/data/networks.tsv"),
                include_str!("../../tests/data/reactance.tsv"), include_str!("../../tests/data/led_timer.tsv")];
            let line = source.iter().flat_map(|s| s.lines()).find(|line| {
                line.starts_with(&format!("fn\t{}\t", stringify!($scalar)))
            }).ok_or("missing generated fixture")?;
            let row: Vec<f64> = line.split('\t').nth(2).ok_or("missing inputs")?
                .split_whitespace().map(str::parse).collect::<Result<_, _>>()?;
            let values: [f64; $n] = row.try_into().map_err(|_| "wrong arity")?;
            for len in [0, 1, 63, 64, 65, 200] {
                let base = values.map(|value| vec![value; len]);
                let mut cases = vec![base.clone()];
                if len > 0 {
                    for column in 0..$n {
                        for bad in [f64::NAN, f64::INFINITY, -f64::MAX] {
                            let mut inputs = base.clone();
                            *inputs.get_mut(column).ok_or("column")?.get_mut(len / 2).ok_or("row")? = bad;
                            cases.push(inputs);
                        }
                    }
                }
                for inputs in cases {
                    let [$($arg),+] = &inputs;
                    let mut out = vec![f64::MAX; len];
                    let mut index = usize::MAX;
                    let mut detail = capi::RmCircuitsDetail { kind: 0, argument: [0;32], reason: [0;96] };
                    // SAFETY: all pointers refer to live, aligned, disjoint arrays and writable locals.
                    let status = unsafe { capi::$export($($arg.as_ptr(), $arg.len(),)+
                        out.as_mut_ptr(), out.len(), &raw mut index, &raw mut detail) };
                    let mut first = None;
                    for (i, actual) in out.iter().enumerate() {
                        let mut row = values;
                        for (value, column) in row.iter_mut().zip(&inputs) {
                            *value = *column.get(i).ok_or("row")?;
                        }
                        let [$($arg),+] = row;
                        match rc::$scalar($($arg),+) {
                            Ok(expected) => assert_eq!(actual.to_bits(), expected.to_bits()),
                            Err(_) => {
                                first.get_or_insert(i);
                                assert_eq!(actual.to_bits(), f64::NAN.to_bits());
                            }
                        }
                    }
                    assert_eq!(index, first.map_or(usize::MAX, |i| i));
                    assert_eq!(status == 0, first.is_none());
                    assert_eq!(status, detail.kind);
                }
                for column in 0..$n {
                    let mut inputs = base.clone();
                    inputs.get_mut(column).ok_or("column")?.push(f64::MAX);
                    let [$($arg),+] = &inputs;
                    let mut out = vec![f64::MAX; len];
                    let mut index = 0;
                    // SAFETY: all pointer/length pairs refer to live, disjoint arrays and locals.
                    let status = unsafe { capi::$export($($arg.as_ptr(), $arg.len(),)+
                        out.as_mut_ptr(), out.len(), &raw mut index, core::ptr::null_mut()) };
                    assert_eq!(status, capi::STATUS_LENGTH);
                    assert_eq!(index, usize::MAX);
                    assert!(out.iter().all(|v| v.to_bits() == f64::MAX.to_bits()));
                }
                let [$($arg),+] = &base;
                let mut index = 0;
                // SAFETY: input pointers are valid; null output is rejected before dereferencing.
                let status = unsafe { capi::$export($($arg.as_ptr(), $arg.len(),)+
                    core::ptr::null_mut(), len, &raw mut index, core::ptr::null_mut()) };
                assert_eq!(status, capi::STATUS_NULL);
            }
            Ok(())
        }
    };
}
check!(
    voltage,
    ohms_law_voltage,
    rm_circuits_ohms_law_voltage_batch,
    [a, b],
    2
);
check!(
    divider,
    voltage_divider,
    rm_circuits_voltage_divider_batch,
    [a, b, c],
    3
);
check!(
    cutoff,
    rc_cutoff_hz,
    rm_circuits_rc_cutoff_hz_batch,
    [a, b],
    2
);
check!(
    resonance,
    lc_resonance_hz,
    rm_circuits_lc_resonance_hz_batch,
    [a, b],
    2
);
check!(
    led,
    led_resistor,
    rm_circuits_led_resistor_batch,
    [a, b, c],
    3
);
check!(
    decibels,
    db_from_power_ratio,
    rm_circuits_db_from_power_ratio_batch,
    [a],
    1
);

#[test]
fn benchmark_choices_have_reasons() {
    let page = include_str!("../../docs/benchmarks.md");
    for (name, decision) in [
        ("ohms_law_voltage", "Yes"),
        ("voltage_divider", "Yes"),
        ("rc_cutoff_hz", "Yes"),
        ("lc_resonance_hz", "Yes"),
        ("led_resistor", "Yes"),
        ("db_from_power_ratio", "No"),
    ] {
        let row = page
            .lines()
            .find(|line| line.starts_with(&format!("| `{name}` |")));
        assert!(
            row.is_some_and(|line| {
                let fields: Vec<_> = line.split('|').map(str::trim).collect();
                fields.get(2).is_some_and(|reason| !reason.is_empty())
                    && fields.get(3) == Some(&decision)
                    && fields.get(4).is_some_and(|reason| !reason.is_empty())
            }),
            "missing choice, decision or reason: {name}"
        );
    }
}
