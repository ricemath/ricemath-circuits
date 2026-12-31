//! Number-form completeness and public integer and ratio entry points.

use ricemath_circuits::{Fraction, led_resistor_ratio, ohms_law_voltage_ratio};

#[test]
fn public_exact_forms_accept_32_and_64_bit_integers() {
    // Inputs are the LED documentation example, expressed as integers and a ratio.
    let expected = led_resistor_ratio(5_i32, 2_i32, (2_i64, 100_i64)).unwrap();
    assert_eq!(
        led_resistor_ratio(5_i64, 2_i64, (2_i64, 100_i64)),
        Ok(expected)
    );
    assert_eq!(
        led_resistor_ratio(5_u32, 2_u32, (2_i64, 100_i64)),
        Ok(expected)
    );
    assert_eq!(
        led_resistor_ratio(5_u64, 2_u64, (2_i64, 100_i64)),
        Ok(expected)
    );
    assert_eq!(
        led_resistor_ratio(5_i64, 2_i32, Fraction::new(2, 100).unwrap()),
        Ok(expected)
    );
}

#[test]
fn exact_forms_reject_invalid_ratios_and_plain_domain_errors() {
    assert!(led_resistor_ratio(5, 2, (2, 0)).is_err());
    assert!(led_resistor_ratio(2, 5, (2, 100)).is_err());
    // Multiplication must report fraction overflow rather than wrap.
    let large = Fraction::new(i128::MAX, 1).unwrap();
    assert!(ohms_law_voltage_ratio(large, large).is_err());
}
