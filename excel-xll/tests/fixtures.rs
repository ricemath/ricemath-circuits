//! Replays the fixtures of `tests/data` through the registered worksheet functions, checks the error values and the
//! coverage of the C header, and checks the user page.

#[cfg(test)]
mod fixtures {
    use ricemath_circuits_xll::{
        ArgInfo, Failure, Func, XLERR_NUM, XLERR_VALUE, Xloper12, all, argument_text, guard,
        type_text, xlAutoFree12,
    };

    const FILES: [&str; 3] = [
        include_str!("../../tests/data/reactance.tsv"),
        include_str!("../../tests/data/networks.tsv"),
        include_str!("../../tests/data/led_timer.tsv"),
    ];
    const HEADER: &str = include_str!("../../capi/include/ricemath_circuits.h");
    const README: &str = include_str!("../README.md");

    fn find(name: &str) -> &'static Func {
        let full = format!("RM.CIRCUITS.{}", name.to_uppercase());
        all()
            .into_iter()
            .find(|f| f.name == full)
            .unwrap_or_else(|| panic!("no function {full}"))
    }

    /// Calls a function and frees the result. Returns the number or the error code.
    fn call(f: &Func, args: &[Xloper12]) -> Result<f64, i32> {
        let pointers: Vec<*const Xloper12> = args.iter().map(core::ptr::from_ref).collect();
        // SAFETY: the pointers are valid for the call.
        let p = unsafe { (f.call)(&pointers) };
        // SAFETY: `p` is a value that the add-in gave out.
        let x = unsafe { *p };
        let r = x
            .as_num()
            .ok_or_else(|| x.as_err().expect("number or error"));
        // SAFETY: `p` came from the add-in and is freed once.
        unsafe { xlAutoFree12(p) };
        r
    }

    fn text_of(f: &Func) -> String {
        // SAFETY: no argument; the result is freed once below.
        let p = unsafe { (f.call)(&[]) };
        // SAFETY: the returned value is a live text result.
        let value = unsafe { *p };
        // SAFETY: the returned value has the string type tag.
        let units = unsafe { value.val.str_ };
        // SAFETY: the first unit holds the length of the following UTF-16 text.
        let len = usize::from(unsafe { *units });
        // SAFETY: the add-in allocated exactly len text units after the length.
        let text = unsafe { core::slice::from_raw_parts(units.wrapping_add(1), len) };
        let s = String::from_utf16(text).unwrap();
        // SAFETY: freed once.
        unsafe { xlAutoFree12(p) };
        s
    }

    #[test]
    fn fixtures_agree_with_the_rust_results() {
        let mut count = 0;
        for file in FILES {
            for line in file.lines().filter(|l| !l.starts_with('#')) {
                let c: Vec<&str> = line.split('\t').collect();
                if c[0] != "fn" {
                    continue;
                }
                let Some(f) = all().into_iter().find(|f| {
                    f.name
                        .eq_ignore_ascii_case(&format!("RM.CIRCUITS.{}", c[1]))
                }) else {
                    continue;
                };
                let args: Vec<Xloper12> = c[2]
                    .split_whitespace()
                    .map(|x| Xloper12::num(x.parse().unwrap()))
                    .collect();
                let want: f64 = c[3].split_whitespace().next().unwrap().parse().unwrap();
                let got =
                    call(f, &args).unwrap_or_else(|e| panic!("{}: error {e} for {line}", c[1]));
                let tol = 1e-12 * want.abs().max(f64::MIN_POSITIVE);
                assert!((got - want).abs() <= tol, "{}: {got} against {want}", c[1]);
                count += 1;
            }
        }
        assert!(count > 100, "only {count} rows replayed");
    }

    #[test]
    fn given_generated_adc_cases_when_called_then_code_and_voltage_replay() {
        let mut count = 0;
        for line in FILES[2].lines().filter(|l| l.starts_with("adc\t")) {
            let cells: Vec<&str> = line.split('\t').collect();
            let values: Vec<f64> = cells[1..].iter().map(|v| v.parse().unwrap()).collect();
            assert_eq!(
                call(
                    find("adc_code"),
                    &[
                        Xloper12::num(values[0]),
                        Xloper12::num(values[1]),
                        Xloper12::num(values[2]),
                    ]
                ),
                Ok(values[3]),
            );
            let got = call(
                find("adc_voltage"),
                &[
                    Xloper12::num(values[3]),
                    Xloper12::num(values[1]),
                    Xloper12::num(values[2]),
                ],
            )
            .unwrap();
            assert!((got - values[4]).abs() <= 1e-12 * values[4].abs());
            count += 1;
        }
        assert!(count > 0);
    }

    #[test]
    fn given_generated_series_cases_when_called_then_membership_and_identity_replay() {
        let series = ["E3", "E6", "E12", "E24", "E48", "E96", "E192"];
        let mut count = 0;
        for line in include_str!("../../tests/data/e_series.tsv")
            .lines()
            .filter(|l| l.starts_with("case\t"))
        {
            let cells: Vec<&str> = line.split('\t').collect();
            let code = series.iter().position(|s| *s == cells[1]).unwrap();
            let value = cells[2].parse().unwrap();
            assert_eq!(
                call(
                    find("is_e_series"),
                    &[
                        Xloper12::num(value),
                        Xloper12::num(f64::from(u32::try_from(code).unwrap())),
                    ]
                ),
                Ok(cells[6].parse().unwrap())
            );
            let got = call(find("identity"), &[Xloper12::num(value)]).unwrap();
            assert_eq!(got.to_bits(), value.to_bits());
            count += 1;
        }
        assert!(count > 0);
    }

    #[test]
    fn given_identity_examples_when_called_then_signed_zero_bits_are_preserved() {
        let mut count = 0;
        for line in include_str!("../../tests/data/plain_api.tsv")
            .lines()
            .filter(|l| l.starts_with("identity("))
        {
            let (call_text, expected) = line.split_once('\t').unwrap();
            let value = call_text
                .strip_prefix("identity(")
                .unwrap()
                .strip_suffix(')')
                .unwrap()
                .parse()
                .unwrap();
            let got = call(find("identity"), &[Xloper12::num(value)]).unwrap();
            assert_eq!(got.to_bits(), expected.parse::<f64>().unwrap().to_bits());
            count += 1;
        }
        assert!(count > 0);
        for value in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
            assert_eq!(
                call(find("identity"), &[Xloper12::num(value)]),
                Err(XLERR_NUM)
            );
        }
    }

    #[test]
    fn given_invalid_adc_inputs_when_called_then_errors_name_the_argument() {
        let row = FILES[2].lines().find(|l| l.starts_with("adc\t")).unwrap();
        let cells: Vec<&str> = row.split('\t').collect();
        let voltage: f64 = cells[1].parse().unwrap();
        let reference: f64 = cells[2].parse().unwrap();
        let bits: f64 = cells[3].parse().unwrap();
        let code: f64 = cells[4].parse().unwrap();
        for bad in [-1.0, bits + 0.5, f64::INFINITY, f64::NAN] {
            assert_eq!(
                call(
                    find("adc_code"),
                    &[
                        Xloper12::num(voltage),
                        Xloper12::num(reference),
                        Xloper12::num(bad),
                    ]
                ),
                Err(XLERR_VALUE)
            );
            assert!(text_of(find("last_error")).starts_with("value: bits:"));
            assert_eq!(
                call(
                    find("adc_voltage"),
                    &[
                        Xloper12::num(bad),
                        Xloper12::num(reference),
                        Xloper12::num(bits),
                    ]
                ),
                Err(XLERR_VALUE)
            );
            assert!(text_of(find("last_error")).starts_with("value: code:"));
        }
        for (name, args, argument) in [
            ("adc_code", [voltage, reference, 0.0], "bits"),
            ("adc_code", [reference + reference, reference, bits], "v_in"),
            ("adc_voltage", [code, 0.0, bits], "v_ref"),
            ("adc_voltage", [2.0_f64.powf(bits), reference, bits], "code"),
        ] {
            assert_eq!(call(find(name), &args.map(Xloper12::num)), Err(XLERR_NUM));
            assert!(text_of(find("last_error")).starts_with(&format!("invalid: {argument}:")));
        }
        assert_eq!(call(find("adc_voltage"), &[]), Err(XLERR_VALUE));
        assert_eq!(
            call(
                find("is_e_series"),
                &[Xloper12::num(voltage), Xloper12::num(-1.0),]
            ),
            Err(XLERR_NUM)
        );
        assert!(text_of(find("last_error")).starts_with("invalid: series:"));
    }

    #[test]
    fn rejected_input_gives_num_and_the_kind_and_argument_name() {
        let f = find("led_resistor");
        let args = [Xloper12::num(1.0), Xloper12::num(2.0), Xloper12::num(0.02)];
        assert_eq!(call(f, &args), Err(XLERR_NUM));
        let last = text_of(find("last_error"));
        assert!(last.starts_with("invalid: v_supply: "), "{last}");
        assert_eq!(
            call(
                f,
                &[Xloper12::num(5.0), Xloper12::num(2.0), Xloper12::num(0.02)]
            )
            .map(f64::round),
            Ok(150.0)
        );
        assert_eq!(text_of(find("last_error")), "");
    }

    #[test]
    fn wrong_argument_types_give_value_and_the_argument_name() {
        let f = find("led_resistor");
        let mut buffer = Vec::new();
        let args = [
            Xloper12::num(5.0),
            Xloper12::text(&mut buffer, "x"),
            Xloper12::num(0.02),
        ];
        assert_eq!(call(f, &args), Err(XLERR_VALUE));
        assert!(text_of(find("last_error")).starts_with("value: v_forward: must be a number"));
        assert_eq!(
            call(
                f,
                &[Xloper12::num(5.0), Xloper12::missing(), Xloper12::num(0.02)]
            ),
            Err(XLERR_VALUE)
        );
        assert_eq!(call(f, &[Xloper12::num(5.0)]), Err(XLERR_VALUE));
        let series = find("nearest_e_series");
        assert_eq!(
            call(series, &[Xloper12::num(4.0), Xloper12::num(1.5)]),
            Err(XLERR_VALUE)
        );
        assert_eq!(
            call(series, &[Xloper12::num(4.0), Xloper12::num(9.0)]),
            Err(XLERR_NUM)
        );
        assert!(text_of(find("last_error")).starts_with("invalid: series: "));
        assert_eq!(
            call(find("db_from_power_ratio"), &[Xloper12::num(f64::NAN)]),
            Err(XLERR_NUM)
        );
    }

<<<<<<< HEAD
/// The plain C functions of the header (no `_u` and no `_propagate` form), without the `rm_circuits_` prefix.
fn plain_c_functions() -> Vec<&'static str> {
    HEADER
        .lines()
        .filter_map(|l| l.strip_prefix("int32_t rm_circuits_"))
        .filter_map(|l| l.split('(').next())
        .filter(|n| {
            !["_u", "_propagate", "_f32", "_ratio", "_i64"]
                .iter()
                .any(|ending| {
                    n.strip_suffix(ending).is_some_and(|base| {
                        HEADER.contains(&format!("int32_t rm_circuits_{base}("))
                    })
                })
        })
        .collect()
}
=======
    #[test]
    fn text_functions_read_marks() {
        let mut buffer = Vec::new();
        assert_eq!(
            call(
                find("resistor_from_mark"),
                &[Xloper12::text(&mut buffer, "4K7")]
            ),
            Ok(4700.0)
        );
        assert_eq!(
            call(
                find("capacitor_from_mark"),
                &[Xloper12::text(&mut buffer, "104")]
            ),
            Ok(100_000.0)
        );
        assert_eq!(
            call(
                find("resistor_from_mark"),
                &[Xloper12::text(&mut buffer, "zz")]
            ),
            Err(XLERR_NUM)
        );
        assert!(text_of(find("last_error")).starts_with("invalid: text: "));
        assert_eq!(
            call(find("resistor_from_mark"), &[Xloper12::num(472.0)]),
            Err(XLERR_VALUE)
        );
    }
>>>>>>> 6c795fb057142c21cdc929b4ff8129f86eab75a6

    #[test]
    fn a_panic_does_not_leave_the_boundary() {
        let p = guard(|| -> Result<f64, Failure> { panic!("test") });
        // SAFETY: a value that the add-in gave out.
        let x = unsafe { *p };
        assert_eq!(x.as_err(), Some(XLERR_VALUE));
        // SAFETY: freed once.
        unsafe { xlAutoFree12(p) };
        assert!(text_of(find("last_error")).starts_with("internal: "));
    }

    #[test]
    fn every_function_has_help_and_a_valid_registration() {
        let funcs = all();
        assert!(funcs.len() <= 60);
        let mut names = std::collections::HashSet::new();
        for f in funcs {
            assert!(names.insert(f.name), "{} twice", f.name);
            assert!(f.name.starts_with("RM.CIRCUITS."));
            assert!(!f.help.is_empty() && f.help.len() <= 255, "{}", f.name);
            assert!(f.args.len() <= 20);
            for ArgInfo { name, help } in f.args {
                assert!(
                    !name.is_empty() && !help.is_empty() && help.len() <= 255,
                    "{}",
                    f.name
                );
            }
            assert_eq!(type_text(f).len(), f.args.len() + 1);
            assert_eq!(
                argument_text(f).matches(',').count() + usize::from(!f.args.is_empty()),
                f.args.len()
            );
        }
    }

    #[test]
    fn given_the_requested_functions_when_checked_then_each_has_a_call_or_technical_reason() {
        let coverage = include_str!("../../docs/language-coverage.md");
        let requested = "adc_code adc_voltage adc_voltage_propagate adc_voltage_u \
            capacitors_parallel capacitors_parallel_u capacitors_series capacitors_series_u \
            delta_to_wye delta_to_wye_propagate delta_to_wye_u divider_best_pair \
            divider_from_e_series e_series_values identity impedance_rlc_parallel \
            impedance_rlc_parallel_propagate impedance_rlc_parallel_u impedance_rlc_series \
            impedance_rlc_series_propagate impedance_rlc_series_u is_e_series \
            led_resistor_from_e_series parallel_exact rc_pair_for_cutoff resistor_best_pair \
            resistor_color_code resistor_color_code_propagate resistor_color_code_u \
            resistor_from_colors timer_555_astable timer_555_astable_propagate \
            timer_555_astable_u timer_555_parts wire_voltage_drop wire_voltage_drop_u \
            wye_to_delta wye_to_delta_propagate wye_to_delta_u";
        assert_eq!(requested.split_whitespace().count(), 39);
        for name in requested.split_whitespace() {
            let registered = all()
                .iter()
                .any(|f| f.name.eq_ignore_ascii_case(&format!("RM.CIRCUITS.{name}")));
            let reasons: Vec<_> = coverage
                .lines()
                .filter_map(|line| {
                    let cells: Vec<_> = line.split('|').map(str::trim).collect();
                    (cells.get(1) == Some(&"excel-xll") && cells.get(2) == Some(&name))
                        .then(|| cells.get(3).copied().unwrap_or_default())
                })
                .collect();
            if registered {
                assert!(reasons.is_empty(), "{name} has an unnecessary exception");
            } else {
                assert_eq!(reasons.len(), 1, "{name} needs one technical reason");
                assert_ne!(reasons[0], "");
                assert!(
                    README.lines().any(|line| {
                        line.starts_with(&format!("- `{name}`:")) && line.contains("not in Excel")
                    }),
                    "{name} needs its reason on the user page"
                );
            }
        }
    }

    /// The plain C functions of the header (no `_u` and no `_propagate` form), without the `rm_circuits_` prefix.
    fn plain_c_functions() -> Vec<&'static str> {
        HEADER
            .lines()
            .filter_map(|l| l.strip_prefix("int32_t rm_circuits_"))
            .filter_map(|l| l.split('(').next())
            .filter(|n| !n.ends_with("_u") && !n.ends_with("_propagate"))
            .collect()
    }

    #[test]
    fn each_public_function_is_registered_or_named_with_its_reason_on_the_page() {
        let registered: Vec<String> = all().iter().map(|f| f.name.to_string()).collect();
        let plain = plain_c_functions();
        assert!(plain.len() > 60);
        for n in plain {
            let name = format!("RM.CIRCUITS.{}", n.to_uppercase());
            if !registered.contains(&name) {
                let line = README
                    .lines()
                    .find(|l| l.contains(&format!("`{n}`")) && l.contains("not in Excel"));
                assert!(
                    line.is_some(),
                    "{n} is neither registered nor named with a reason on the page"
                );
            }
        }
    }

    #[test]
    fn the_page_describes_each_registered_function() {
        for f in all() {
            let line = README
                .lines()
                .find(|l| l.starts_with(&format!("- `{}(", f.name)));
            assert!(line.is_some(), "{} is not on the page", f.name);
            for a in f.args {
                assert!(
                    line.unwrap().contains(a.name),
                    "{}: argument {} is not on the page",
                    f.name,
                    a.name
                );
            }
        }
    }
}
