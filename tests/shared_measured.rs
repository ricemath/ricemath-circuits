//! The measured-value types are those of the shared number crate.

use num_core::measured::Measured as Shared;
use ricemath_circuits::{Fraction, Measured, UncertainError, ohms_law_current_u};

#[test]
fn shared_value_goes_into_a_u_function() {
    let v: Shared<f64> = Shared::exact(5.0);
    let r: Shared<f64> = Shared::new(1000.0, 10.0).unwrap();
    let out = ohms_law_current_u(v, r).unwrap();
    assert_eq!(out.value, 0.005);
}

#[test]
fn fraction_gives_an_exact_input() {
    let m = Measured::<f64>::from_fraction(Fraction::new(1, 4).unwrap()).unwrap();
    assert_eq!((m.value(), m.std_dev()), (0.25, 0.0));
}

#[test]
fn shared_error_text_is_unchanged() {
    fn make() -> Result<Measured<f64>, UncertainError> {
        Ok(Measured::new(1.0, -1.0)?)
    }
    assert_eq!(
        make().unwrap_err().to_string(),
        "std_dev is negative, infinite or NaN"
    );
}
