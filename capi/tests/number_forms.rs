//! Regression checks for C number forms.
use core::ptr;
use ricemath_circuits_capi::{
    RmRatio, STATUS_INVALID, STATUS_LENGTH, STATUS_NULL, STATUS_OK, STATUS_OVERFLOW,
    rm_circuits_db_from_power_ratio_i64, rm_circuits_ohms_law_voltage_f32,
    rm_circuits_ohms_law_voltage_i64, rm_circuits_ohms_law_voltage_ratio, rm_circuits_series_f32,
};

#[test]
fn rounded_integer_is_refused() {
    let mut out = 0.0;
    // SAFETY: out is writable and detail may be null.
    let status = unsafe {
        rm_circuits_db_from_power_ratio_i64((1_i64 << 53) + 1, &raw mut out, ptr::null_mut())
    };
    assert_eq!(status, STATUS_INVALID);
}

#[test]
fn index_forms_have_exports_and_examples_or_a_page_reason() {
    let header = include_str!("../include/ricemath_circuits.h");
    let examples = include_str!("number_form_examples.rs");
    let page = include_str!("../../docs/c-api.md");
    for row in include_str!("../../docs/number-forms.tsv").lines().skip(1) {
        let fields: Vec<_> = row.split('\t').collect();
        let Some(name) = fields.get(1) else {
            assert!(fields.len() > 1, "index lacks function column");
            return;
        };
        for (column, form) in [(3, "f32"), (5, "ratio"), (6, "i64")] {
            let symbol = format!("rm_circuits_{name}_{form}(");
            if fields.get(column) == Some(&"-") {
                assert!(!header.contains(&symbol));
                assert!(page.contains(&format!("`{name}`")));
            } else {
                assert!(header.contains(&symbol), "missing {symbol}");
                assert!(examples.contains(&format!("fn {name}_{form}_example()")));
            }
        }
    }
}

#[test]
fn ratios_are_checked_and_outputs_are_atomic() {
    let sentinel = RmRatio { num: -1, den: 1 };
    let mut out = sentinel;
    // SAFETY: out is writable; the optional detail is null.
    {
        assert_eq!(
            // SAFETY: all pointers refer to live local buffers; detail may be null.
            unsafe {
                rm_circuits_ohms_law_voltage_ratio(
                    RmRatio { num: 1, den: 0 },
                    RmRatio { num: 1, den: 1 },
                    &raw mut out,
                    ptr::null_mut(),
                )
            },
            STATUS_INVALID
        );
        assert_eq!(out, sentinel);
        assert_eq!(
            // SAFETY: all pointers refer to live local buffers; detail may be null.
            unsafe { rm_circuits_ohms_law_voltage_i64(i64::MAX, 2, &raw mut out, ptr::null_mut()) },
            STATUS_OVERFLOW
        );
        assert_eq!(out, sentinel);
        assert_eq!(
            // SAFETY: all pointers refer to live local buffers; detail may be null.
            unsafe {
                rm_circuits_ohms_law_voltage_i64(
                    (1_i64 << 53) + 1,
                    1,
                    &raw mut out,
                    ptr::null_mut(),
                )
            },
            STATUS_OK
        );
        assert_eq!(
            out,
            RmRatio {
                num: (1_i64 << 53) + 1,
                den: 1
            }
        );
        assert_eq!(
            // SAFETY: all pointers refer to live local buffers; detail may be null.
            unsafe {
                rm_circuits_ohms_law_voltage_ratio(
                    RmRatio { num: 2, den: -4 },
                    RmRatio { num: 2, den: 1 },
                    &raw mut out,
                    ptr::null_mut(),
                )
            },
            STATUS_OK
        );
        assert_eq!(out, RmRatio { num: -1, den: 1 });
    }
}

#[test]
fn float_overflow_and_list_lengths_are_checked() {
    let mut out = -1.0_f32;
    // SAFETY: all buffers have the lengths passed to the C calls.
    {
        assert_eq!(
            // SAFETY: all pointers refer to live local buffers; detail may be null.
            unsafe {
                rm_circuits_ohms_law_voltage_f32(f32::MAX, 2.0, &raw mut out, ptr::null_mut())
            },
            STATUS_OVERFLOW
        );
        assert_eq!(out.to_bits(), (-1.0_f32).to_bits());
        assert_eq!(
            // SAFETY: all pointers refer to live local buffers; detail may be null.
            unsafe {
                rm_circuits_series_f32([1.0; 65].as_ptr(), 65, &raw mut out, ptr::null_mut())
            },
            STATUS_LENGTH
        );
        assert_eq!(
            // SAFETY: all pointers refer to live local buffers; detail may be null.
            unsafe { rm_circuits_series_f32(ptr::null(), 0, &raw mut out, ptr::null_mut()) },
            STATUS_NULL
        );
    }
}
