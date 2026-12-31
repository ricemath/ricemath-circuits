//! Batch C boundary; declarations are in `include/ricemath_circuits_batch.h`.
use super::{Fail, RmCircuitsDetail, STATUS_LENGTH, guard, input, nn, put, rc};

macro_rules! batch {
    ($export:ident, $rust:ident, [$(($arg:ident, $len:ident)),+]) => {
        /// Writes all rows and returns the first scalar error, with its zero-based index.
        ///
        /// # Safety
        /// Inputs describe readable aligned arrays. Output describes a writable aligned array,
        /// disjoint from all inputs. `first_error` is writable and disjoint from all arrays.
        /// Non-null detail is writable and disjoint from all other arguments. Pointers are
        /// required even for empty arrays; lengths must fit in `isize::MAX` bytes.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $export(
            $($arg: *const f64, $len: usize,)+ out: *mut f64, out_len: usize,
            first_error: *mut usize, detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                nn(first_error.cast_const(), "first_error")?;
                if out_len > (isize::MAX as usize) / size_of::<f64>() {
                    return Err(Fail { kind: STATUS_LENGTH, argument: "out", reason: "is too long" });
                }
                $(let $arg = input($arg, $len, stringify!($arg))?;)+
                // SAFETY: validated pointer and byte length; caller promises a disjoint writable array.
                let output = unsafe { core::slice::from_raw_parts_mut(out, out_len) };
                let result = rc::batch::$rust($($arg,)+ output);
                let index = match result {
                    Err(rc::batch::BatchError::Element { index, .. }) => index,
                    _ => usize::MAX,
                };
                put(first_error, index, "first_error")?;
                match result {
                    Ok(()) => Ok(()),
                    Err(rc::batch::BatchError::Element { error, .. }) => Err(error.into()),
                    Err(rc::batch::BatchError::Length { input, .. }) => Err(Fail {
                        kind: STATUS_LENGTH, argument: input, reason: "length differs from out",
                    }),
                }
            })
        }
    };
}

batch!(
    rm_circuits_ohms_law_voltage_batch,
    ohms_law_voltage_batch,
    [(current, current_len), (resistance, resistance_len)]
);
batch!(
    rm_circuits_voltage_divider_batch,
    voltage_divider_batch,
    [
        (v_in, v_in_len),
        (r_top, r_top_len),
        (r_bottom, r_bottom_len)
    ]
);
batch!(
    rm_circuits_rc_cutoff_hz_batch,
    rc_cutoff_hz_batch,
    [(r, r_len), (c, c_len)]
);
batch!(
    rm_circuits_lc_resonance_hz_batch,
    lc_resonance_hz_batch,
    [
        (inductance_h, inductance_h_len),
        (capacitance_f, capacitance_f_len)
    ]
);
batch!(
    rm_circuits_led_resistor_batch,
    led_resistor_batch,
    [
        (v_supply, v_supply_len),
        (v_forward, v_forward_len),
        (current_a, current_a_len)
    ]
);
batch!(
    rm_circuits_db_from_power_ratio_batch,
    db_from_power_ratio_batch,
    [(ratio, ratio_len)]
);
