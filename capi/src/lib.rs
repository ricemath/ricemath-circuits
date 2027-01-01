//! C interface of `ricemath-circuits`.
//!
//! Every export is `rm_circuits_<name>` and returns an `i32` status (see the `STATUS_*` constants). The header is
//! `include/ricemath_circuits.h`, written by `tools/gen_capi.py` from this file. Unsafe code is only at the C
//! boundary, and each use has a `// SAFETY:` comment.

mod batch;
pub use batch::*;

use core::panic::AssertUnwindSafe;
use core::slice;
use ricemath_circuits as rc;
use std::panic::catch_unwind;

/// The operation succeeded.
pub const STATUS_OK: i32 = 0;
/// An argument is invalid.
pub const STATUS_INVALID: i32 = 1;
/// A buffer length is invalid.
pub const STATUS_LENGTH: i32 = 2;
/// The result overflowed.
pub const STATUS_OVERFLOW: i32 = 3;
/// A required pointer is null.
pub const STATUS_NULL: i32 = 4;
/// An internal failure was caught.
pub const STATUS_INTERNAL: i32 = 5;

/// The detail of an error: the kind, the argument name and the reason (both end with a zero byte).
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsDetail {
    /// Status code of the error.
    pub kind: i32,
    /// Zero-terminated argument name.
    pub argument: [u8; 32],
    /// Zero-terminated error reason.
    pub reason: [u8; 96],
}

/// A measured number: a value and a standard deviation.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsMeasured {
    /// Nominal result or measured input.
    pub value: f64,
    /// Standard deviation of the value.
    pub std_dev: f64,
}

/// A result with an uncertainty. `warning` is 0 (none), 1 (near limit) or 2 (outside calibration).
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsUncertain {
    /// Nominal result or measured input.
    pub value: f64,
    /// Standard deviation of the value.
    pub std_dev: f64,
    /// Warning code: zero for none, one for near limit, two for outside calibration.
    pub warning: i32,
}

/// The times of a 555 timer in astable mode.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsAstable555 {
    /// Time high s.
    pub time_high_s: f64,
    /// Time low s.
    pub time_low_s: f64,
    /// Period s.
    pub period_s: f64,
    /// Frequency hz.
    pub frequency_hz: f64,
    /// Duty.
    pub duty: f64,
}

/// The answer of `led_resistor_from_e_series`.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsLedResistorChoice {
    /// Exact ohm.
    pub exact_ohm: f64,
    /// Resistor ohm.
    pub resistor_ohm: f64,
    /// Real current a.
    pub real_current_a: f64,
    /// Resistor power w.
    pub resistor_power_w: f64,
    /// Led power w.
    pub led_power_w: f64,
    /// Supply power w.
    pub supply_power_w: f64,
    /// Efficiency.
    pub efficiency: f64,
}

/// The answer of `divider_from_e_series`.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsDividerChoice {
    /// R top.
    pub r_top: f64,
    /// R bottom.
    pub r_bottom: f64,
    /// Real v out.
    pub real_v_out: f64,
    /// Error percent.
    pub error_percent: f64,
    /// Current a.
    pub current_a: f64,
    /// Power top w.
    pub power_top_w: f64,
    /// Power bottom w.
    pub power_bottom_w: f64,
    /// Source resistance ohm.
    pub source_resistance_ohm: f64,
}

/// The answer of `wire_voltage_drop`.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsWireVoltageDrop {
    /// Resistance ohm.
    pub resistance_ohm: f64,
    /// Drop v.
    pub drop_v: f64,
    /// Drop percent.
    pub drop_percent: f64,
    /// Load voltage v.
    pub load_voltage_v: f64,
    /// Loss w.
    pub loss_w: f64,
}

/// A complex impedance.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsImpedance {
    /// Real.
    pub real: f64,
    /// Imag.
    pub imag: f64,
    /// Magnitude.
    pub magnitude: f64,
    /// Phase rad.
    pub phase_rad: f64,
}

/// A best pair of resistors. `kind` is 0 (single), 1 (series) or 2 (parallel).
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsPair {
    /// Status code of the error.
    pub kind: i32,
    /// First.
    pub first: f64,
    /// Second.
    pub second: f64,
    /// Nominal result or measured input.
    pub value: f64,
}

/// The value read from resistor bands. `has_temp_coeff` is 0 or 1.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmCircuitsResistorColors {
    /// Nominal result or measured input.
    pub value: f64,
    /// Tolerance percent.
    pub tolerance_percent: f64,
    /// Has temp coeff.
    pub has_temp_coeff: i32,
    /// Temp coeff ppm.
    pub temp_coeff_ppm: f64,
}

struct Fail {
    kind: i32,
    argument: &'static str,
    reason: &'static str,
}

impl Fail {
    const fn null(argument: &'static str) -> Self {
        Self {
            kind: STATUS_NULL,
            argument,
            reason: "is a null pointer",
        }
    }
    const fn invalid(argument: &'static str, reason: &'static str) -> Self {
        Self {
            kind: STATUS_INVALID,
            argument,
            reason,
        }
    }
}

impl From<rc::Error> for Fail {
    fn from(e: rc::Error) -> Self {
        match e {
            rc::Error::Invalid { input, rule } => Self {
                kind: if rule.contains("fit in") {
                    STATUS_OVERFLOW
                } else {
                    STATUS_INVALID
                },
                argument: input,
                reason: rule,
            },
            rc::Error::NoValue { input } => Self {
                kind: STATUS_INVALID,
                argument: input,
                reason: "has no value: no free source gives it",
            },
            _ => Self {
                kind: STATUS_INTERNAL,
                argument: "",
                reason: "unknown error",
            },
        }
    }
}

impl From<rc::UncertainError> for Fail {
    fn from(e: rc::UncertainError) -> Self {
        match e {
            rc::UncertainError::BadStdDev { input } => Self {
                kind: STATUS_INVALID,
                argument: if input.is_empty() { "std_dev" } else { input },
                reason: "is negative, infinite or NaN",
            },
            rc::UncertainError::BadCorrelation { reason } => Self {
                kind: STATUS_INVALID,
                argument: "correlation",
                reason,
            },
            rc::UncertainError::Unavailable(u) => Self {
                kind: STATUS_INVALID,
                argument: "",
                reason: u.reason,
            },
            rc::UncertainError::Plain(p) => p.into(),
            _ => Self {
                kind: STATUS_INTERNAL,
                argument: "",
                reason: "unknown error",
            },
        }
    }
}

fn copy_text<const N: usize>(dst: &mut [u8; N], text: &str) {
    *dst = [0; N];
    for (slot, byte) in dst.iter_mut().take(N - 1).zip(text.bytes()) {
        *slot = byte;
    }
}

/// Writes the detail (when the pointer is not null) and gives the status.
fn report(detail: *mut RmCircuitsDetail, fail: &Fail) -> i32 {
    if !detail.is_null() {
        let mut d = RmCircuitsDetail {
            kind: fail.kind,
            argument: [0; 32],
            reason: [0; 96],
        };
        copy_text(&mut d.argument, fail.argument);
        copy_text(&mut d.reason, fail.reason);
        // SAFETY: the caller promises that a non-null `detail` points to a writable `RmCircuitsDetail`.
        unsafe { detail.write(d) };
    }
    fail.kind
}

fn clear(detail: *mut RmCircuitsDetail) {
    if !detail.is_null() {
        // SAFETY: the caller promises that a non-null `detail` points to a writable `RmCircuitsDetail`.
        unsafe {
            detail.write(RmCircuitsDetail {
                kind: 0,
                argument: [0; 32],
                reason: [0; 96],
            });
        }
    }
}

/// Runs `f`; a panic becomes `STATUS_INTERNAL`. The result is written by `f` only on success.
fn guard(detail: *mut RmCircuitsDetail, f: impl FnOnce() -> Result<(), Fail>) -> i32 {
    match catch_unwind(AssertUnwindSafe(f)) {
        Ok(Ok(())) => {
            clear(detail);
            STATUS_OK
        }
        Ok(Err(fail)) => report(detail, &fail),
        Err(_) => report(
            detail,
            &Fail {
                kind: STATUS_INTERNAL,
                argument: "",
                reason: "internal error",
            },
        ),
    }
}

fn nn<T>(p: *const T, name: &'static str) -> Result<(), Fail> {
    if p.is_null() {
        Err(Fail::null(name))
    } else {
        Ok(())
    }
}

/// Reads a slice of `len` items. A null pointer is an error, also when `len` is 0.
fn input<'a, T>(p: *const T, len: usize, name: &'static str) -> Result<&'a [T], Fail> {
    nn(p, name)?;
    if len > (isize::MAX as usize) / size_of::<T>().max(1) {
        return Err(Fail {
            kind: STATUS_LENGTH,
            argument: name,
            reason: "is too long",
        });
    }
    // SAFETY: `p` is not null and the caller promises that it points to `len` readable items.
    Ok(unsafe { slice::from_raw_parts(p, len) })
}

fn put<T>(p: *mut T, v: T, name: &'static str) -> Result<(), Fail> {
    nn(p.cast_const(), name)?;
    // SAFETY: `p` is not null and the caller promises that it is writable.
    unsafe { p.write(v) };
    Ok(())
}

fn series_of(code: i32) -> Result<rc::Series, Fail> {
    Ok(match code {
        0 => rc::Series::E3,
        1 => rc::Series::E6,
        2 => rc::Series::E12,
        3 => rc::Series::E24,
        4 => rc::Series::E48,
        5 => rc::Series::E96,
        6 => rc::Series::E192,
        _ => return Err(Fail::invalid("series", "must be 0 (E3) to 6 (E192)")),
    })
}

fn warning_code(w: Option<rc::Warning>) -> i32 {
    match w.map(|w| w.kind) {
        None => 0,
        Some(rc::WarningKind::NearLimit) => 1,
        Some(_) => 2,
    }
}

fn unc(u: rc::Uncertain<f64>) -> RmCircuitsUncertain {
    RmCircuitsUncertain {
        value: u.value,
        std_dev: u.std_dev,
        warning: warning_code(u.warning),
    }
}

fn meas(m: RmCircuitsMeasured) -> Result<rc::Measured<f64>, Fail> {
    Ok(rc::Measured::new(m.value, m.std_dev).map_err(rc::UncertainError::from)?)
}

fn corr_matrix<const N: usize>(p: *const f64) -> Result<Option<[[f64; N]; N]>, Fail> {
    if p.is_null() {
        return Ok(None);
    }
    let flat = input(p, N * N, "correlation")?;
    let mut m = [[0.0; N]; N];
    for (cell, value) in m.iter_mut().flatten().zip(flat) {
        *cell = *value;
    }
    Ok(Some(m))
}

fn array_in<const N: usize>(p: *const f64, name: &'static str) -> Result<[f64; N], Fail> {
    let s = input(p, N, name)?;
    let mut a = [0.0; N];
    a.copy_from_slice(s);
    Ok(a)
}

/// The plain, `_u` and `_propagate` exports of a function of `$n` numbers that gives one number.
macro_rules! scalar {
    ($cp:ident, $plain:ident, $cu:ident, $u:ident, $cg:ident, $prop:ident, $n:literal, [$($arg:ident),+]) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cp($($arg: f64,)+ out: *mut f64, detail: *mut RmCircuitsDetail) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                put(out, rc::$plain($($arg),+)?, "out")
            })
        }
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cu(
            $($arg: RmCircuitsMeasured,)+ out: *mut RmCircuitsUncertain, detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                let r = rc::$u($(meas($arg)?),+)?;
                put(out, unc(r), "out")
            })
        }
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cg(
            values: *const f64, std_devs: *const f64, correlation: *const f64,
            out: *mut RmCircuitsUncertain, gradient: *mut f64, detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                nn(gradient.cast_const(), "gradient")?;
                let v = array_in::<$n>(values, "values")?;
                let s = array_in::<$n>(std_devs, "std_devs")?;
                let c = corr_matrix::<$n>(correlation)?;
                let p = rc::$prop(&v, &s, c.as_ref())?;
                put(out, unc(p.output), "out")?;
                for (i, g) in p.gradient.iter().enumerate() {
                    // SAFETY: `gradient` is not null and the caller promises room for `$n` numbers.
                    unsafe { gradient.wrapping_add(i).write(*g) };
                }
                Ok(())
            })
        }
    };
}

// ---- scalar families (generated list) ----

scalar!(
    rm_circuits_reactance_capacitor,
    reactance_capacitor,
    rm_circuits_reactance_capacitor_u,
    reactance_capacitor_u,
    rm_circuits_reactance_capacitor_propagate,
    reactance_capacitor_propagate,
    2,
    [frequency_hz, capacitance_f]
);
scalar!(
    rm_circuits_reactance_inductor,
    reactance_inductor,
    rm_circuits_reactance_inductor_u,
    reactance_inductor_u,
    rm_circuits_reactance_inductor_propagate,
    reactance_inductor_propagate,
    2,
    [frequency_hz, inductance_h]
);
scalar!(
    rm_circuits_rc_time_constant,
    rc_time_constant,
    rm_circuits_rc_time_constant_u,
    rc_time_constant_u,
    rm_circuits_rc_time_constant_propagate,
    rc_time_constant_propagate,
    2,
    [r, c]
);
scalar!(
    rm_circuits_rl_time_constant,
    rl_time_constant,
    rm_circuits_rl_time_constant_u,
    rl_time_constant_u,
    rm_circuits_rl_time_constant_propagate,
    rl_time_constant_propagate,
    2,
    [inductance_h, r]
);
scalar!(
    rm_circuits_rc_charge_voltage,
    rc_charge_voltage,
    rm_circuits_rc_charge_voltage_u,
    rc_charge_voltage_u,
    rm_circuits_rc_charge_voltage_propagate,
    rc_charge_voltage_propagate,
    4,
    [v_in, r, c, time_s]
);
scalar!(
    rm_circuits_rc_discharge_voltage,
    rc_discharge_voltage,
    rm_circuits_rc_discharge_voltage_u,
    rc_discharge_voltage_u,
    rm_circuits_rc_discharge_voltage_propagate,
    rc_discharge_voltage_propagate,
    4,
    [v_start, r, c, time_s]
);
scalar!(
    rm_circuits_rc_time_to_voltage,
    rc_time_to_voltage,
    rm_circuits_rc_time_to_voltage_u,
    rc_time_to_voltage_u,
    rm_circuits_rc_time_to_voltage_propagate,
    rc_time_to_voltage_propagate,
    4,
    [v_in, r, c, v_target]
);
scalar!(
    rm_circuits_rc_cutoff_hz,
    rc_cutoff_hz,
    rm_circuits_rc_cutoff_hz_u,
    rc_cutoff_hz_u,
    rm_circuits_rc_cutoff_hz_propagate,
    rc_cutoff_hz_propagate,
    2,
    [r, c]
);
scalar!(
    rm_circuits_rl_cutoff_hz,
    rl_cutoff_hz,
    rm_circuits_rl_cutoff_hz_u,
    rl_cutoff_hz_u,
    rm_circuits_rl_cutoff_hz_propagate,
    rl_cutoff_hz_propagate,
    2,
    [r, inductance_h]
);
scalar!(
    rm_circuits_rc_lowpass_gain,
    rc_lowpass_gain,
    rm_circuits_rc_lowpass_gain_u,
    rc_lowpass_gain_u,
    rm_circuits_rc_lowpass_gain_propagate,
    rc_lowpass_gain_propagate,
    3,
    [frequency_hz, r, c]
);
scalar!(
    rm_circuits_rc_highpass_gain,
    rc_highpass_gain,
    rm_circuits_rc_highpass_gain_u,
    rc_highpass_gain_u,
    rm_circuits_rc_highpass_gain_propagate,
    rc_highpass_gain_propagate,
    3,
    [frequency_hz, r, c]
);
scalar!(
    rm_circuits_rc_lowpass_phase_rad,
    rc_lowpass_phase_rad,
    rm_circuits_rc_lowpass_phase_rad_u,
    rc_lowpass_phase_rad_u,
    rm_circuits_rc_lowpass_phase_rad_propagate,
    rc_lowpass_phase_rad_propagate,
    3,
    [frequency_hz, r, c]
);
scalar!(
    rm_circuits_rc_highpass_phase_rad,
    rc_highpass_phase_rad,
    rm_circuits_rc_highpass_phase_rad_u,
    rc_highpass_phase_rad_u,
    rm_circuits_rc_highpass_phase_rad_propagate,
    rc_highpass_phase_rad_propagate,
    3,
    [frequency_hz, r, c]
);
scalar!(
    rm_circuits_lc_resonance_hz,
    lc_resonance_hz,
    rm_circuits_lc_resonance_hz_u,
    lc_resonance_hz_u,
    rm_circuits_lc_resonance_hz_propagate,
    lc_resonance_hz_propagate,
    2,
    [inductance_h, capacitance_f]
);
scalar!(
    rm_circuits_quality_factor_series,
    quality_factor_series,
    rm_circuits_quality_factor_series_u,
    quality_factor_series_u,
    rm_circuits_quality_factor_series_propagate,
    quality_factor_series_propagate,
    3,
    [r, inductance_h, capacitance_f]
);
scalar!(
    rm_circuits_quality_factor_parallel,
    quality_factor_parallel,
    rm_circuits_quality_factor_parallel_u,
    quality_factor_parallel_u,
    rm_circuits_quality_factor_parallel_propagate,
    quality_factor_parallel_propagate,
    3,
    [r, inductance_h, capacitance_f]
);
scalar!(
    rm_circuits_bandwidth_hz,
    bandwidth_hz,
    rm_circuits_bandwidth_hz_u,
    bandwidth_hz_u,
    rm_circuits_bandwidth_hz_propagate,
    bandwidth_hz_propagate,
    2,
    [center_hz, q]
);
scalar!(
    rm_circuits_capacitor_energy_j,
    capacitor_energy_j,
    rm_circuits_capacitor_energy_j_u,
    capacitor_energy_j_u,
    rm_circuits_capacitor_energy_j_propagate,
    capacitor_energy_j_propagate,
    2,
    [capacitance_f, voltage]
);
scalar!(
    rm_circuits_inductor_energy_j,
    inductor_energy_j,
    rm_circuits_inductor_energy_j_u,
    inductor_energy_j_u,
    rm_circuits_inductor_energy_j_propagate,
    inductor_energy_j_propagate,
    2,
    [inductance_h, current]
);
scalar!(
    rm_circuits_ohms_law_voltage,
    ohms_law_voltage,
    rm_circuits_ohms_law_voltage_u,
    ohms_law_voltage_u,
    rm_circuits_ohms_law_voltage_propagate,
    ohms_law_voltage_propagate,
    2,
    [current, resistance]
);
scalar!(
    rm_circuits_ohms_law_current,
    ohms_law_current,
    rm_circuits_ohms_law_current_u,
    ohms_law_current_u,
    rm_circuits_ohms_law_current_propagate,
    ohms_law_current_propagate,
    2,
    [voltage, resistance]
);
scalar!(
    rm_circuits_ohms_law_resistance,
    ohms_law_resistance,
    rm_circuits_ohms_law_resistance_u,
    ohms_law_resistance_u,
    rm_circuits_ohms_law_resistance_propagate,
    ohms_law_resistance_propagate,
    2,
    [voltage, current]
);
scalar!(
    rm_circuits_power_from_voltage,
    power_from_voltage,
    rm_circuits_power_from_voltage_u,
    power_from_voltage_u,
    rm_circuits_power_from_voltage_propagate,
    power_from_voltage_propagate,
    2,
    [voltage, resistance]
);
scalar!(
    rm_circuits_power_from_current,
    power_from_current,
    rm_circuits_power_from_current_u,
    power_from_current_u,
    rm_circuits_power_from_current_propagate,
    power_from_current_propagate,
    2,
    [current, resistance]
);
scalar!(
    rm_circuits_voltage_divider,
    voltage_divider,
    rm_circuits_voltage_divider_u,
    voltage_divider_u,
    rm_circuits_voltage_divider_propagate,
    voltage_divider_propagate,
    3,
    [v_in, r_top, r_bottom]
);
scalar!(
    rm_circuits_current_divider,
    current_divider,
    rm_circuits_current_divider_u,
    current_divider_u,
    rm_circuits_current_divider_propagate,
    current_divider_propagate,
    3,
    [i_in, r_branch, r_other]
);
scalar!(
    rm_circuits_voltage_divider_loaded,
    voltage_divider_loaded,
    rm_circuits_voltage_divider_loaded_u,
    voltage_divider_loaded_u,
    rm_circuits_voltage_divider_loaded_propagate,
    voltage_divider_loaded_propagate,
    4,
    [v_in, r_top, r_bottom, r_load]
);
scalar!(
    rm_circuits_wheatstone_voltage,
    wheatstone_voltage,
    rm_circuits_wheatstone_voltage_u,
    wheatstone_voltage_u,
    rm_circuits_wheatstone_voltage_propagate,
    wheatstone_voltage_propagate,
    5,
    [v_in, r1, r2, r3, r4]
);
scalar!(
    rm_circuits_wheatstone_unknown,
    wheatstone_unknown,
    rm_circuits_wheatstone_unknown_u,
    wheatstone_unknown_u,
    rm_circuits_wheatstone_unknown_propagate,
    wheatstone_unknown_propagate,
    3,
    [r1, r2, r3]
);
scalar!(
    rm_circuits_awg_from_diameter_mm,
    awg_from_diameter_mm,
    rm_circuits_awg_from_diameter_mm_u,
    awg_from_diameter_mm_u,
    rm_circuits_awg_from_diameter_mm_propagate,
    awg_from_diameter_mm_propagate,
    1,
    [diameter_mm]
);
scalar!(
    rm_circuits_wire_resistance,
    wire_resistance,
    rm_circuits_wire_resistance_u,
    wire_resistance_u,
    rm_circuits_wire_resistance_propagate,
    wire_resistance_propagate,
    3,
    [length_m, area_m2, resistivity_ohm_m]
);
scalar!(
    rm_circuits_led_resistor,
    led_resistor,
    rm_circuits_led_resistor_u,
    led_resistor_u,
    rm_circuits_led_resistor_propagate,
    led_resistor_propagate,
    3,
    [v_supply, v_forward, current_a]
);
scalar!(
    rm_circuits_led_resistor_power_w,
    led_resistor_power_w,
    rm_circuits_led_resistor_power_w_u,
    led_resistor_power_w_u,
    rm_circuits_led_resistor_power_w_propagate,
    led_resistor_power_w_propagate,
    3,
    [v_supply, v_forward, current_a]
);
scalar!(
    rm_circuits_timer_555_monostable,
    timer_555_monostable,
    rm_circuits_timer_555_monostable_u,
    timer_555_monostable_u,
    rm_circuits_timer_555_monostable_propagate,
    timer_555_monostable_propagate,
    2,
    [r, c]
);
scalar!(
    rm_circuits_opamp_gain_inverting,
    opamp_gain_inverting,
    rm_circuits_opamp_gain_inverting_u,
    opamp_gain_inverting_u,
    rm_circuits_opamp_gain_inverting_propagate,
    opamp_gain_inverting_propagate,
    2,
    [r_f, r_in]
);
scalar!(
    rm_circuits_opamp_gain_noninverting,
    opamp_gain_noninverting,
    rm_circuits_opamp_gain_noninverting_u,
    opamp_gain_noninverting_u,
    rm_circuits_opamp_gain_noninverting_propagate,
    opamp_gain_noninverting_propagate,
    2,
    [r_f, r_g]
);
scalar!(
    rm_circuits_opamp_output_difference,
    opamp_output_difference,
    rm_circuits_opamp_output_difference_u,
    opamp_output_difference_u,
    rm_circuits_opamp_output_difference_propagate,
    opamp_output_difference_propagate,
    3,
    [gain, v_plus, v_minus]
);
scalar!(
    rm_circuits_opamp_bandwidth_hz,
    opamp_bandwidth_hz,
    rm_circuits_opamp_bandwidth_hz_u,
    opamp_bandwidth_hz_u,
    rm_circuits_opamp_bandwidth_hz_propagate,
    opamp_bandwidth_hz_propagate,
    2,
    [gain_bandwidth_hz, noise_gain]
);
scalar!(
    rm_circuits_db_from_power_ratio,
    db_from_power_ratio,
    rm_circuits_db_from_power_ratio_u,
    db_from_power_ratio_u,
    rm_circuits_db_from_power_ratio_propagate,
    db_from_power_ratio_propagate,
    1,
    [ratio]
);
scalar!(
    rm_circuits_db_from_amplitude_ratio,
    db_from_amplitude_ratio,
    rm_circuits_db_from_amplitude_ratio_u,
    db_from_amplitude_ratio_u,
    rm_circuits_db_from_amplitude_ratio_propagate,
    db_from_amplitude_ratio_propagate,
    1,
    [ratio]
);
scalar!(
    rm_circuits_power_ratio_from_db,
    power_ratio_from_db,
    rm_circuits_power_ratio_from_db_u,
    power_ratio_from_db_u,
    rm_circuits_power_ratio_from_db_propagate,
    power_ratio_from_db_propagate,
    1,
    [db]
);
scalar!(
    rm_circuits_amplitude_ratio_from_db,
    amplitude_ratio_from_db,
    rm_circuits_amplitude_ratio_from_db_u,
    amplitude_ratio_from_db_u,
    rm_circuits_amplitude_ratio_from_db_propagate,
    amplitude_ratio_from_db_propagate,
    1,
    [db]
);
scalar!(
    rm_circuits_dbm_from_watt,
    dbm_from_watt,
    rm_circuits_dbm_from_watt_u,
    dbm_from_watt_u,
    rm_circuits_dbm_from_watt_propagate,
    dbm_from_watt_propagate,
    1,
    [watt]
);
scalar!(
    rm_circuits_watt_from_dbm,
    watt_from_dbm,
    rm_circuits_watt_from_dbm_u,
    watt_from_dbm_u,
    rm_circuits_watt_from_dbm_propagate,
    watt_from_dbm_propagate,
    1,
    [dbm]
);
scalar!(
    rm_circuits_battery_life_h,
    battery_life_h,
    rm_circuits_battery_life_h_u,
    battery_life_h_u,
    rm_circuits_battery_life_h_propagate,
    battery_life_h_propagate,
    2,
    [capacity_ah, current_a]
);

// ---- other exports ----

macro_rules! one_out {
    ($name:ident, $rust:ident, [$($arg:ident: $t:ty),*]) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $name($($arg: $t,)* out: *mut f64, detail: *mut RmCircuitsDetail) -> i32 {
            guard(detail, || { nn(out.cast_const(), "out")?; put(out, rc::$rust($($arg),*)?, "out") })
        }
    };
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_identity(
    value: f64,
    out: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || put(out, rc::identity(value), "out"))
}
one_out!(rm_circuits_awg_diameter_mm, awg_diameter_mm, [gauge: i32]);
one_out!(rm_circuits_awg_area_mm2, awg_area_mm2, [gauge: i32]);
one_out!(rm_circuits_adc_voltage, adc_voltage, [code: u32, v_ref: f64, bits: u32]);

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_adc_code(
    v_in: f64,
    v_ref: f64,
    bits: u32,
    out: *mut u32,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        put(out, rc::adc_code(v_in, v_ref, bits)?, "out")
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_adc_voltage_u(
    code: u32,
    v_ref: RmCircuitsMeasured,
    bits: u32,
    out: *mut RmCircuitsUncertain,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        put(
            out,
            unc(rc::adc_voltage_u(code, meas(v_ref)?, bits)?),
            "out",
        )
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_adc_voltage_propagate(
    code: u32,
    bits: u32,
    values: *const f64,
    std_devs: *const f64,
    correlation: *const f64,
    out: *mut RmCircuitsUncertain,
    gradient: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        nn(gradient.cast_const(), "gradient")?;
        let v = array_in::<1>(values, "values")?;
        let s = array_in::<1>(std_devs, "std_devs")?;
        let c = corr_matrix::<1>(correlation)?;
        let p = rc::adc_voltage_propagate(code, bits, &v, &s, c.as_ref())?;
        put(out, unc(p.output), "out")?;
        put(gradient, p.gradient[0], "gradient")
    })
}

macro_rules! slice_fn {
    ($cp:ident, $plain:ident, $cu:ident, $u:ident) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cp(
            values: *const f64,
            len: usize,
            out: *mut f64,
            detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                let s = input(values, len, "values")?;
                put(out, rc::$plain(s)?, "out")
            })
        }
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cu(
            values: *const RmCircuitsMeasured,
            len: usize,
            out: *mut RmCircuitsUncertain,
            detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                let s = input(values, len, "values")?;
                // Allocation is not allowed: convert in chunks is not possible, so check each item first.
                for m in s {
                    meas(*m)?;
                }
                let r = fold_u(s, rc::$u)?;
                put(out, unc(r), "out")
            })
        }
    };
}

type SliceU = fn(&[rc::Measured<f64>]) -> Result<rc::Uncertain<f64>, rc::UncertainError>;

/// Calls a library `_u` function on a slice of measured numbers without allocation.
fn fold_u(s: &[RmCircuitsMeasured], f: SliceU) -> Result<rc::Uncertain<f64>, Fail> {
    // `Measured` has the same layout rules as two numbers, but its fields are private: build items one by one
    // in a fixed stack buffer. The buffer holds at most 64 items.
    const MAX: usize = 64;
    if s.len() > MAX {
        return Err(Fail {
            kind: STATUS_LENGTH,
            argument: "values",
            reason: "has more than 64 items",
        });
    }
    let mut buf = [rc::Measured::exact(0.0); MAX];
    for (slot, m) in buf.iter_mut().zip(s) {
        *slot = meas(*m)?;
    }
    Ok(f(buf
        .get(..s.len())
        .ok_or(Fail::invalid("values", "invalid length"))?)?)
}

slice_fn!(rm_circuits_series, series, rm_circuits_series_u, series_u);
slice_fn!(
    rm_circuits_parallel,
    parallel,
    rm_circuits_parallel_u,
    parallel_u
);
slice_fn!(
    rm_circuits_capacitors_series,
    capacitors_series,
    rm_circuits_capacitors_series_u,
    capacitors_series_u
);
slice_fn!(
    rm_circuits_capacitors_parallel,
    capacitors_parallel,
    rm_circuits_capacitors_parallel_u,
    capacitors_parallel_u
);

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_parallel_exact(
    values: *const u64,
    len: usize,
    numerator: *mut u64,
    denominator: *mut u64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(numerator.cast_const(), "numerator")?;
        nn(denominator.cast_const(), "denominator")?;
        let (n, d) = rc::parallel_exact(input(values, len, "values")?)?;
        put(numerator, n, "numerator")?;
        put(denominator, d, "denominator")
    })
}

fn text<'a>(p: *const u8, len: usize) -> Result<&'a str, Fail> {
    core::str::from_utf8(input(p, len, "text")?).map_err(|_| Fail::invalid("text", "must be UTF-8"))
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_resistor_from_mark(
    text_ptr: *const u8,
    len: usize,
    out: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        put(out, rc::resistor_from_mark(text(text_ptr, len)?)?, "out")
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_capacitor_from_mark(
    text_ptr: *const u8,
    len: usize,
    out: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        put(out, rc::capacitor_from_mark(text(text_ptr, len)?)?, "out")
    })
}

macro_rules! series_fn {
    ($name:ident, $rust:ident) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $name(
            value: f64,
            series: i32,
            out: *mut f64,
            detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                put(out, rc::$rust(value, series_of(series)?)?, "out")
            })
        }
    };
}
series_fn!(rm_circuits_e_series_below, e_series_below);
series_fn!(rm_circuits_e_series_above, e_series_above);
series_fn!(rm_circuits_nearest_e_series, nearest_e_series);

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_is_e_series(
    value: f64,
    series: i32,
    out: *mut i32,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        put(
            out,
            i32::from(rc::is_e_series(value, series_of(series)?)),
            "out",
        )
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_series_tolerance_percent(
    series: i32,
    out: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        put(
            out,
            rc::series_tolerance_percent(series_of(series)?)?,
            "out",
        )
    })
}

/// Copies the base values of a series (3 digits each) to `out` (room for `capacity`); `needed` gets the count.
/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_e_series_values(
    series: i32,
    out: *mut u16,
    capacity: usize,
    needed: *mut usize,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(needed.cast_const(), "needed")?;
        let v = rc::e_series_values(series_of(series)?);
        if capacity < v.len() {
            put(needed, v.len(), "needed")?;
            return Err(Fail {
                kind: STATUS_LENGTH,
                argument: "capacity",
                reason: "is too small",
            });
        }
        nn(out.cast_const(), "out")?;
        for (i, x) in v.iter().enumerate() {
            // SAFETY: `out` is not null and the caller promises room for `capacity` (at least `v.len()`) items.
            unsafe { out.wrapping_add(i).write(*x) };
        }
        put(needed, v.len(), "needed")
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_divider_best_pair(
    ratio: f64,
    series: i32,
    total_min: f64,
    total_max: f64,
    top: *mut f64,
    bottom: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(top.cast_const(), "top")?;
        nn(bottom.cast_const(), "bottom")?;
        let (t, b) = rc::divider_best_pair(ratio, series_of(series)?, total_min, total_max)?;
        put(top, t, "top")?;
        put(bottom, b, "bottom")
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_rc_pair_for_cutoff(
    frequency_hz: f64,
    series: i32,
    c_min_f: f64,
    c_max_f: f64,
    r: *mut f64,
    c: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(r.cast_const(), "r")?;
        nn(c.cast_const(), "c")?;
        let (rv, cv) = rc::rc_pair_for_cutoff(frequency_hz, series_of(series)?, c_min_f, c_max_f)?;
        put(r, rv, "r")?;
        put(c, cv, "c")
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_timer_555_parts(
    frequency_hz: f64,
    duty: f64,
    series: i32,
    c: f64,
    ra: *mut f64,
    rb: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(ra.cast_const(), "ra")?;
        nn(rb.cast_const(), "rb")?;
        let (a, b) = rc::timer_555_parts(frequency_hz, duty, series_of(series)?, c)?;
        put(ra, a, "ra")?;
        put(rb, b, "rb")
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_resistor_best_pair(
    value: f64,
    series: i32,
    out: *mut RmCircuitsPair,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let p = rc::resistor_best_pair(value, series_of(series)?)?;
        let kind = match p.kind {
            rc::PairKind::Single => 0,
            rc::PairKind::Series => 1,
            _ => 2,
        };
        put(
            out,
            RmCircuitsPair {
                kind,
                first: p.first,
                second: p.second,
                value: p.value,
            },
            "out",
        )
    })
}

macro_rules! triple_fn {
    ($name:ident, $rust:ident, [$a:ident, $b:ident, $c:ident]) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $name(
            $a: f64,
            $b: f64,
            $c: f64,
            out: *mut f64,
            detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                let r = rc::$rust($a, $b, $c)?;
                for (i, x) in r.iter().enumerate() {
                    // SAFETY: `out` is not null and the caller promises room for 3 numbers.
                    unsafe { out.wrapping_add(i).write(*x) };
                }
                Ok(())
            })
        }
    };
}
triple_fn!(rm_circuits_delta_to_wye, delta_to_wye, [r_ab, r_bc, r_ca]);
triple_fn!(rm_circuits_wye_to_delta, wye_to_delta, [r_a, r_b, r_c]);

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_timer_555_astable(
    ra: f64,
    rb: f64,
    c: f64,
    out: *mut RmCircuitsAstable555,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let a = rc::timer_555_astable(ra, rb, c)?;
        put(
            out,
            RmCircuitsAstable555 {
                time_high_s: a.time_high_s,
                time_low_s: a.time_low_s,
                period_s: a.period_s,
                frequency_hz: a.frequency_hz,
                duty: a.duty,
            },
            "out",
        )
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_led_resistor_from_e_series(
    v_supply: f64,
    v_forward: f64,
    current_a: f64,
    leds_in_series: u32,
    series: i32,
    out: *mut RmCircuitsLedResistorChoice,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let c = rc::led_resistor_from_e_series(
            v_supply,
            v_forward,
            current_a,
            leds_in_series,
            series_of(series)?,
        )?;
        put(
            out,
            RmCircuitsLedResistorChoice {
                exact_ohm: c.exact_ohm,
                resistor_ohm: c.resistor_ohm,
                real_current_a: c.real_current_a,
                resistor_power_w: c.resistor_power_w,
                led_power_w: c.led_power_w,
                supply_power_w: c.supply_power_w,
                efficiency: c.efficiency,
            },
            "out",
        )
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_divider_from_e_series(
    v_in: f64,
    v_out: f64,
    series: i32,
    total_min: f64,
    total_max: f64,
    out: *mut RmCircuitsDividerChoice,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let c = rc::divider_from_e_series(v_in, v_out, series_of(series)?, total_min, total_max)?;
        put(
            out,
            RmCircuitsDividerChoice {
                r_top: c.r_top,
                r_bottom: c.r_bottom,
                real_v_out: c.real_v_out,
                error_percent: c.error_percent,
                current_a: c.current_a,
                power_top_w: c.power_top_w,
                power_bottom_w: c.power_bottom_w,
                source_resistance_ohm: c.source_resistance_ohm,
            },
            "out",
        )
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_wire_voltage_drop(
    current_a: f64,
    length_m: f64,
    area_mm2: f64,
    resistivity_ohm_m: f64,
    v_supply: f64,
    circuit: i32,
    out: *mut RmCircuitsWireVoltageDrop,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let circuit = match circuit {
            0 => rc::WireCircuit::TwoWire,
            1 => rc::WireCircuit::ThreePhase,
            _ => {
                return Err(Fail::invalid(
                    "circuit",
                    "must be 0 (two wire) or 1 (three phase)",
                ));
            }
        };
        let w = rc::wire_voltage_drop(
            current_a,
            length_m,
            area_mm2,
            resistivity_ohm_m,
            v_supply,
            circuit,
        )?;
        put(
            out,
            RmCircuitsWireVoltageDrop {
                resistance_ohm: w.resistance_ohm,
                drop_v: w.drop_v,
                drop_percent: w.drop_percent,
                load_voltage_v: w.load_voltage_v,
                loss_w: w.loss_w,
            },
            "out",
        )
    })
}

macro_rules! impedance_fn {
    ($name:ident, $rust:ident) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $name(
            frequency_hz: f64,
            r: f64,
            inductance_h: f64,
            capacitance_f: f64,
            out: *mut RmCircuitsImpedance,
            detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                let z = rc::$rust(frequency_hz, r, inductance_h, capacitance_f)?;
                put(
                    out,
                    RmCircuitsImpedance {
                        real: z.real,
                        imag: z.imag,
                        magnitude: z.magnitude,
                        phase_rad: z.phase_rad,
                    },
                    "out",
                )
            })
        }
    };
}
impedance_fn!(rm_circuits_impedance_rlc_series, impedance_rlc_series);
impedance_fn!(rm_circuits_impedance_rlc_parallel, impedance_rlc_parallel);

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_tolerance(
    value: f64,
    percent: f64,
    out: *mut RmCircuitsMeasured,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let m = rc::tolerance(value, percent)?;
        put(
            out,
            RmCircuitsMeasured {
                value: m.value(),
                std_dev: m.std_dev(),
            },
            "out",
        )
    })
}

fn color_of(code: i32) -> Result<rc::Color, Fail> {
    use rc::Color::{
        Black, Blue, Brown, Gold, Green, Grey, Orange, Red, Silver, Violet, White, Yellow,
    };
    Ok(match code {
        0 => Black,
        1 => Brown,
        2 => Red,
        3 => Orange,
        4 => Yellow,
        5 => Green,
        6 => Blue,
        7 => Violet,
        8 => Grey,
        9 => White,
        10 => Gold,
        11 => Silver,
        12 => rc::Color::None,
        _ => return Err(Fail::invalid("bands", "has a colour code outside 0 to 12")),
    })
}

fn color_code(c: rc::Color) -> i32 {
    (0..=12)
        .find(|&i| color_of(i).is_ok_and(|x| x == c))
        .unwrap_or(12)
}

/// Colour codes: 0 black, 1 brown, 2 red, 3 orange, 4 yellow, 5 green, 6 blue, 7 violet, 8 grey, 9 white,
/// 10 gold, 11 silver, 12 none.
/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_resistor_from_colors(
    bands: *const i32,
    len: usize,
    out: *mut RmCircuitsResistorColors,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let s = input(bands, len, "bands")?;
        if s.len() > 6 {
            return Err(rc::Error::Invalid {
                input: "bands",
                rule: "must have 3, 4, 5 or 6 colours",
            }
            .into());
        }
        let mut buf = [rc::Color::None; 6];
        for (slot, c) in buf.iter_mut().zip(s) {
            *slot = color_of(*c)?;
        }
        let r = rc::resistor_from_colors(
            buf.get(..s.len())
                .ok_or(Fail::invalid("values", "invalid length"))?,
        )?;
        put(
            out,
            RmCircuitsResistorColors {
                value: r.value,
                tolerance_percent: r.tolerance_percent,
                has_temp_coeff: i32::from(r.temp_coeff_ppm.is_some()),
                temp_coeff_ppm: r.temp_coeff_ppm.unwrap_or(0.0),
            },
            "out",
        )
    })
}

/// Writes `bands` colour codes to `out` (room for `bands` items).
/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_resistor_color_code(
    value: f64,
    tolerance_percent: f64,
    bands: usize,
    out: *mut i32,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        if bands > 5 {
            return Err(rc::Error::Invalid {
                input: "bands",
                rule: "must be 3, 4 or 5",
            }
            .into());
        }
        let mut buf = [rc::Color::None; 5];
        rc::resistor_color_code(
            value,
            tolerance_percent,
            bands,
            buf.get_mut(..bands)
                .ok_or(Fail::invalid("bands", "invalid count"))?,
        )?;
        for (i, c) in buf.iter().take(bands).enumerate() {
            // SAFETY: `out` is not null and the caller promises room for `bands` items.
            unsafe { out.wrapping_add(i).write(color_code(*c)) };
        }
        Ok(())
    })
}

// ---- functions with several outputs, and the `_u` and `_propagate` forms of the step functions ----

fn put_set<const M: usize>(
    out: *mut RmCircuitsUncertain,
    r: &[rc::Uncertain<f64>; M],
) -> Result<(), Fail> {
    nn(out.cast_const(), "out")?;
    for (i, x) in r.iter().enumerate() {
        // SAFETY: `out` is not null and the caller promises room for `M` items.
        unsafe { out.wrapping_add(i).write(unc(*x)) };
    }
    Ok(())
}

/// The `_u` and `_propagate` exports of a function of `$n` numbers with `$m` outputs. `jacobian` is row by row.
macro_rules! multi {
    ($cu:ident, $u:ident, $cg:ident, $prop:ident, $m:literal, $n:literal, [$($arg:ident),+]) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cu(
            $($arg: RmCircuitsMeasured,)+ out: *mut RmCircuitsUncertain, detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                put_set::<$m>(out, &rc::$u($(meas($arg)?),+)?)
            })
        }
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cg(
            values: *const f64, std_devs: *const f64, correlation: *const f64,
            out: *mut RmCircuitsUncertain, jacobian: *mut f64, detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                nn(jacobian.cast_const(), "jacobian")?;
                let v = array_in::<$n>(values, "values")?;
                let s = array_in::<$n>(std_devs, "std_devs")?;
                let c = corr_matrix::<$n>(correlation)?;
                let p = rc::$prop(&v, &s, c.as_ref())?;
                put_set::<$m>(out, &p.outputs)?;
                for (k, row) in p.jacobian.iter().enumerate() {
                    for (i, x) in row.iter().enumerate() {
                        // SAFETY: `jacobian` is not null and the caller promises room for `$m` times `$n` numbers.
                        unsafe { jacobian.wrapping_add(k * $n + i).write(*x) };
                    }
                }
                Ok(())
            })
        }
    };
}
/// The `_u` export of `wire_voltage_drop`: five measured inputs, a circuit code, five uncertain outputs.
/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_wire_voltage_drop_u(
    current_a: RmCircuitsMeasured,
    length_m: RmCircuitsMeasured,
    area_mm2: RmCircuitsMeasured,
    resistivity_ohm_m: RmCircuitsMeasured,
    v_supply: RmCircuitsMeasured,
    circuit: i32,
    out: *mut RmCircuitsUncertain,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        let circuit = match circuit {
            0 => rc::WireCircuit::TwoWire,
            1 => rc::WireCircuit::ThreePhase,
            _ => {
                return Err(Fail::invalid(
                    "circuit",
                    "must be 0 (two wire) or 1 (three phase)",
                ));
            }
        };
        let r = rc::wire_voltage_drop_u(
            meas(current_a)?,
            meas(length_m)?,
            meas(area_mm2)?,
            meas(resistivity_ohm_m)?,
            meas(v_supply)?,
            circuit,
        )?;
        put_set::<5>(out, &r)
    })
}
multi!(
    rm_circuits_timer_555_astable_u,
    timer_555_astable_u,
    rm_circuits_timer_555_astable_propagate,
    timer_555_astable_propagate,
    5,
    3,
    [ra, rb, c]
);
multi!(
    rm_circuits_delta_to_wye_u,
    delta_to_wye_u,
    rm_circuits_delta_to_wye_propagate,
    delta_to_wye_propagate,
    3,
    3,
    [r_ab, r_bc, r_ca]
);
multi!(
    rm_circuits_wye_to_delta_u,
    wye_to_delta_u,
    rm_circuits_wye_to_delta_propagate,
    wye_to_delta_propagate,
    3,
    3,
    [r_a, r_b, r_c]
);
multi!(
    rm_circuits_impedance_rlc_series_u,
    impedance_rlc_series_u,
    rm_circuits_impedance_rlc_series_propagate,
    impedance_rlc_series_propagate,
    4,
    4,
    [frequency_hz, r, inductance_h, capacitance_f]
);
multi!(
    rm_circuits_impedance_rlc_parallel_u,
    impedance_rlc_parallel_u,
    rm_circuits_impedance_rlc_parallel_propagate,
    impedance_rlc_parallel_propagate,
    4,
    4,
    [frequency_hz, r, inductance_h, capacitance_f]
);

/// The `_u` and `_propagate` exports of an E series step function (the gradient is 0).
macro_rules! series_u {
    ($cu:ident, $u:ident, $cg:ident, $prop:ident) => {
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cu(
            value: RmCircuitsMeasured,
            series: i32,
            out: *mut RmCircuitsUncertain,
            detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                put(out, unc(rc::$u(meas(value)?, series_of(series)?)?), "out")
            })
        }
        /// Calls the corresponding circuits operation and writes its result on success.
        ///
        /// # Safety
        /// Non-null pointers must be aligned and valid for the documented input or output length.
        /// Output regions must be writable and must not overlap inputs or other outputs.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $cg(
            values: *const f64,
            std_devs: *const f64,
            correlation: *const f64,
            series: i32,
            out: *mut RmCircuitsUncertain,
            gradient: *mut f64,
            detail: *mut RmCircuitsDetail,
        ) -> i32 {
            guard(detail, || {
                nn(out.cast_const(), "out")?;
                nn(gradient.cast_const(), "gradient")?;
                let v = array_in::<1>(values, "values")?;
                let s = array_in::<1>(std_devs, "std_devs")?;
                let c = corr_matrix::<1>(correlation)?;
                let p = rc::$prop(&v, &s, c.as_ref(), series_of(series)?)?;
                put(out, unc(p.output), "out")?;
                put(gradient, p.gradient[0], "gradient")
            })
        }
    };
}
series_u!(
    rm_circuits_e_series_below_u,
    e_series_below_u,
    rm_circuits_e_series_below_propagate,
    e_series_below_propagate
);
series_u!(
    rm_circuits_e_series_above_u,
    e_series_above_u,
    rm_circuits_e_series_above_propagate,
    e_series_above_propagate
);
series_u!(
    rm_circuits_nearest_e_series_u,
    nearest_e_series_u,
    rm_circuits_nearest_e_series_propagate,
    nearest_e_series_propagate
);

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_resistor_color_code_u(
    value: RmCircuitsMeasured,
    tolerance_percent: f64,
    bands: usize,
    colors: *mut i32,
    out: *mut RmCircuitsUncertain,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        nn(colors.cast_const(), "colors")?;
        if bands > 5 {
            return Err(rc::Error::Invalid {
                input: "bands",
                rule: "must be 3, 4 or 5",
            }
            .into());
        }
        let mut buf = [rc::Color::None; 5];
        let r = rc::resistor_color_code_u(
            meas(value)?,
            tolerance_percent,
            bands,
            buf.get_mut(..bands)
                .ok_or(Fail::invalid("bands", "invalid count"))?,
        )?;
        put(out, unc(r), "out")?;
        for (i, c) in buf.iter().take(bands).enumerate() {
            // SAFETY: `colors` is not null and the caller promises room for `bands` items.
            unsafe { colors.wrapping_add(i).write(color_code(*c)) };
        }
        Ok(())
    })
}

/// Calls the corresponding circuits operation and writes its result on success.
///
/// # Safety
/// Non-null pointers must be aligned and valid for the documented input or output length.
/// Output regions must be writable and must not overlap inputs or other outputs.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_resistor_color_code_propagate(
    values: *const f64,
    std_devs: *const f64,
    correlation: *const f64,
    tolerance_percent: f64,
    bands: usize,
    colors: *mut i32,
    out: *mut RmCircuitsUncertain,
    gradient: *mut f64,
    detail: *mut RmCircuitsDetail,
) -> i32 {
    guard(detail, || {
        nn(out.cast_const(), "out")?;
        nn(colors.cast_const(), "colors")?;
        nn(gradient.cast_const(), "gradient")?;
        if bands > 5 {
            return Err(rc::Error::Invalid {
                input: "bands",
                rule: "must be 3, 4 or 5",
            }
            .into());
        }
        let v = array_in::<1>(values, "values")?;
        let s = array_in::<1>(std_devs, "std_devs")?;
        let c = corr_matrix::<1>(correlation)?;
        let mut buf = [rc::Color::None; 5];
        let p = rc::resistor_color_code_propagate(
            &v,
            &s,
            c.as_ref(),
            tolerance_percent,
            bands,
            buf.get_mut(..bands)
                .ok_or(Fail::invalid("bands", "invalid count"))?,
        )?;
        put(out, unc(p.output), "out")?;
        put(gradient, p.gradient[0], "gradient")?;
        for (i, c) in buf.iter().take(bands).enumerate() {
            // SAFETY: `colors` is not null and the caller promises room for `bands` items.
            unsafe { colors.wrapping_add(i).write(color_code(*c)) };
        }
        Ok(())
    })
}

mod number_forms;
pub use number_forms::*;

/// A signed exact ratio at the C boundary.
#[repr(C)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct RmRatio {
    /// Signed numerator of the fraction.
    pub num: i64,
    /// Nonzero denominator of the fraction.
    pub den: i64,
}

impl RmRatio {
    fn pair(self, name: &'static str) -> Result<(i64, i64), Fail> {
        if self.den == 0 {
            return Err(Fail::invalid(name, "denominator must be nonzero"));
        }
        Ok((self.num, self.den))
    }

    fn from_fraction(value: rc::Fraction) -> Result<Self, Fail> {
        let overflow = || Fail {
            kind: STATUS_OVERFLOW,
            argument: "result",
            reason: "exact ratio does not fit in int64_t",
        };
        Ok(Self {
            num: i64::try_from(value.numer()).map_err(|_| overflow())?,
            den: i64::try_from(value.denom()).map_err(|_| overflow())?,
        })
    }
}

fn ratio_real(value: RmRatio, name: &'static str) -> Result<f64, Fail> {
    use rc::ExactNumber;
    let pair = value.pair(name)?;
    let fraction = pair
        .to_fraction()
        .ok_or(Fail::invalid(name, "invalid ratio"))?;
    let size = fraction.numer().unsigned_abs();
    if fraction.denom() == 1 && 128 - size.leading_zeros() > 53 + size.trailing_zeros() {
        return Err(Fail::invalid(
            name,
            "integer cannot be represented by double",
        ));
    }
    fraction
        .to_f64()
        .ok_or(Fail::invalid(name, "invalid ratio"))
}

fn integer_real(value: i64, name: &'static str) -> Result<f64, Fail> {
    use rc::ExactNumber;
    value.to_f64().ok_or(Fail::invalid(
        name,
        "integer cannot be represented by double",
    ))
}

#[expect(
    clippy::cast_possible_truncation,
    reason = "checked single precision boundary rounding"
)]
fn single(value: f64) -> Result<f32, Fail> {
    let result = value as f32;
    if !result.is_finite() {
        return Err(Fail {
            kind: STATUS_OVERFLOW,
            argument: "result",
            reason: "result is outside float range",
        });
    }
    Ok(result)
}
