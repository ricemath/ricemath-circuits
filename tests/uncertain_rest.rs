//! Remaining uncertainty forms and documented exclusions.

use ricemath_circuits::{Measured, identity, identity_u};

#[test]
fn given_a_measured_value_when_identity_is_applied_then_its_analytic_spread_is_unchanged() {
    // Generated bit patterns cover both signs, subnormals and non-finite values.
    let mut bits = 1_u64;
    for _ in 0..4096 {
        bits = bits.wrapping_mul(6_364_136_223_846_793_005).wrapping_add(1);
        let value = f64::from_bits(bits);
        let spread = f64::from_bits(bits & 0x7fef_ffff_ffff_ffff);
        let input = Measured::new(value, spread).unwrap();
        let output = identity_u(input);
        assert_eq!(output.value.to_bits(), identity(value).to_bits());
        // df/dx = 1, so sqrt((df/dx * spread)^2) = spread.
        assert_eq!(output.std_dev.to_bits(), spread.to_bits());
        assert_eq!(output.warning, None);
    }
}

#[test]
fn given_exact_special_values_when_identity_is_applied_then_value_bits_and_zero_spread_survive() {
    for value in [0.0, -0.0, f64::INFINITY, f64::NEG_INFINITY, f64::NAN] {
        let output = identity_u(Measured::exact(value));
        assert_eq!(output.value.to_bits(), identity(value).to_bits());
        assert_eq!(output.std_dev.to_bits(), 0.0_f64.to_bits());
        assert_eq!(output.warning, None);
    }
}

#[test]
fn given_the_six_functions_when_the_number_forms_are_read_then_each_has_a_form_or_a_reason() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("docs/number-forms").is_dir() {
        return; // The number-form index is a repository document.
    }
    for (module, name) in [
        ("led_timer", "timer_555_parts"),
        ("lib", "identity"),
        ("pairs", "divider_best_pair"),
        ("reactance", "rc_pair_for_cutoff"),
        ("pairs", "resistor_best_pair"),
        ("uncertain", "tolerance"),
    ] {
        let list =
            std::fs::read_to_string(root.join(format!("docs/number-forms/{module}.tsv"))).unwrap();
        let row = list
            .lines()
            .find(|line| line.split('\t').next() == Some(name))
            .unwrap();
        let cells: Vec<_> = row.split('\t').collect();
        assert!(
            cells[3] == "yes"
                || (cells[8].starts_with("uncertain: ") && !cells[8].contains("to do")),
            "{name}: {row}"
        );
    }
}
