//! Regression checks for C number forms.
use core::ptr;
use ricemath_circuits_capi::*;

#[test]
fn rounded_integer_is_refused() {
    let mut out = 0.0;
    // SAFETY: out is writable and detail may be null.
    let status = unsafe {
        rm_circuits_db_from_power_ratio_i64((1_i64 << 53) + 1, &raw mut out, ptr::null_mut())
    };
    assert_eq!(status, STATUS_INVALID);
}
