//! Reactance, impedance, RC and RL timing, filters, resonance and stored energy.

use crate::network::{
    FREE, Limit, NOT_NEGATIVE, POSITIVE, PropagatedSet, all_finite, check_all, one, result_ok,
    warning,
};
use crate::pairs::{EQUAL, each_value, neighbours};
use crate::propagate;
use crate::series::{MAX_VALUE, MIN_VALUE};
use crate::{Error, Measured, Propagated, Series, Uncertain, UncertainError};
use core::f64::consts::{FRAC_PI_2, PI};

const TAU: f64 = 2.0 * PI;

/// Makes the `_u` and `_propagate` forms of a function with one output.
macro_rules! forms {
    ($u:ident, $p:ident, $plain:ident, $core:ident, $grad:ident, $n:literal, [$($arg:ident),+],
     $names:ident, $limits:ident, [$($ex:literal),+]) => {
        #[doc = concat!("[`", stringify!($plain), "`] for measured inputs, in the same order. The gradient is exact.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, ", stringify!($u), "};\nlet r = ", stringify!($u), "(", $(concat!("Measured::exact(", $ex, "),")),+, ").unwrap();\nassert!(r.value.is_finite() && r.std_dev == 0.0);\n```")]
        pub fn $u($($arg: Measured<f64>),+) -> Result<Uncertain<f64>, UncertainError> {
            $p(&[$($arg.value()),+], &[$($arg.std_dev()),+], None).map(|p| p.output)
        }

        #[doc = concat!("[`", stringify!($plain), "`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::", stringify!($p), "(&[", $($ex, ","),+, "], &[0.0; ", $n, "], None).unwrap();\nassert!(p.gradient.iter().all(|g| g.is_finite()));\n```")]
        pub fn $p(
            values: &[f64; $n],
            std_devs: &[f64; $n],
            correlation: Option<&[[f64; $n]; $n]>,
        ) -> Result<Propagated<f64, $n>, UncertainError> {
            one($core, $grad, &$names, &$limits, values, std_devs, correlation)
        }
    };
}

// ---- Reactance ----------------------------------------------------------------------------------------------

fn xc_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(1.0 / (TAU * v[0] * v[1]))
}
fn xc_grad(v: &[f64; 2]) -> [f64; 2] {
    let x = 1.0 / (TAU * v[0] * v[1]);
    [-x / v[0], -x / v[1]]
}
const XC: [&str; 2] = ["frequency_hz", "capacitance_f"];
const XC_L: [Limit; 2] = [POSITIVE, POSITIVE];

/// The reactance magnitude `1 / (2 pi f C)` (ohm) of a capacitor.
///
/// Valid range: `frequency_hz` (hertz) and `capacitance_f` (farad) finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let x = ricemath_circuits::reactance_capacitor(1000.0, 1e-6).unwrap();
/// assert!((x - 159.154_943_091_895_35).abs() < 1e-10);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.3), section 15.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#reactance_capacitor`.
/// <!-- bib:end -->
pub fn reactance_capacitor(frequency_hz: f64, capacitance_f: f64) -> Result<f64, Error> {
    check_all(&[frequency_hz, capacitance_f], &XC, &XC_L)?;
    xc_core(&[frequency_hz, capacitance_f])
}
forms!(
    reactance_capacitor_u,
    reactance_capacitor_propagate,
    reactance_capacitor,
    xc_core,
    xc_grad,
    2,
    [frequency_hz, capacitance_f],
    XC,
    XC_L,
    ["1000.0", "1e-6"]
);

fn xl_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(TAU * v[0] * v[1])
}
fn xl_grad(v: &[f64; 2]) -> [f64; 2] {
    [TAU * v[1], TAU * v[0]]
}
const XL: [&str; 2] = ["frequency_hz", "inductance_h"];
const XL_L: [Limit; 2] = [NOT_NEGATIVE, NOT_NEGATIVE];

/// The reactance `2 pi f L` (ohm) of an inductor.
///
/// Valid range: `frequency_hz` (hertz) and `inductance_h` (henry) finite and not negative. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let x = ricemath_circuits::reactance_inductor(1000.0, 0.01).unwrap();
/// assert!((x - 62.831_853_071_795_86).abs() < 1e-10);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.8), section 15.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#reactance_inductor`.
/// <!-- bib:end -->
pub fn reactance_inductor(frequency_hz: f64, inductance_h: f64) -> Result<f64, Error> {
    check_all(&[frequency_hz, inductance_h], &XL, &XL_L)?;
    xl_core(&[frequency_hz, inductance_h])
}
forms!(
    reactance_inductor_u,
    reactance_inductor_propagate,
    reactance_inductor,
    xl_core,
    xl_grad,
    2,
    [frequency_hz, inductance_h],
    XL,
    XL_L,
    ["1000.0", "0.01"]
);

// ---- Impedance ----------------------------------------------------------------------------------------------

/// A complex impedance in rectangular and polar form.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Impedance {
    /// The real part (ohm).
    pub real: f64,
    /// The imaginary part (ohm); positive when the network is inductive.
    pub imag: f64,
    /// The magnitude (ohm).
    pub magnitude: f64,
    /// The phase in radian, from -pi to pi.
    pub phase_rad: f64,
}

type Jacobian = [[f64; 4]; 4];

/// The entries `i` of two arrays of four; zero when `i` is outside (never, for `i < 4`).
fn pair(a: &[f64; 4], b: &[f64; 4], i: usize) -> (f64, f64) {
    (
        a.get(i).copied().unwrap_or(0.0),
        b.get(i).copied().unwrap_or(0.0),
    )
}

/// Rectangular parts and their derivatives by the inputs give the four outputs and the Jacobian.
fn polar(re: f64, im: f64, dre: [f64; 4], dim: [f64; 4]) -> ([f64; 4], Jacobian) {
    let mag = libm::hypot(re, im);
    let jac = [
        dre,
        dim,
        core::array::from_fn(|i| {
            let (a, b) = pair(&dre, &dim, i);
            (re * a + im * b) / mag
        }),
        core::array::from_fn(|i| {
            let (a, b) = pair(&dre, &dim, i);
            (re * b - im * a) / (mag * mag)
        }),
    ];
    ([re, im, mag, libm::atan2(im, re)], jac)
}

/// The four outputs (real, imag, magnitude, phase) and the Jacobian of a series RLC at `[f, r, l, c]`.
fn z_series(v: &[f64; 4]) -> ([f64; 4], Jacobian) {
    let [f, r, l, c] = *v;
    let w = TAU * f;
    let x = w * l - 1.0 / (w * c);
    let dx = [TAU * l + 1.0 / (TAU * f * f * c), 0.0, w, 1.0 / (w * c * c)];
    polar(r, x, [0.0, 1.0, 0.0, 0.0], dx)
}

/// The same for a parallel RLC: admittance `g + j b` with `g = 1 / r`.
fn z_parallel(v: &[f64; 4]) -> ([f64; 4], Jacobian) {
    let [f, r, l, c] = *v;
    let w = TAU * f;
    let g = 1.0 / r;
    let b = w * c - 1.0 / (w * l);
    let dg = [0.0, -g * g, 0.0, 0.0];
    let db = [TAU * c + 1.0 / (TAU * f * f * l), 0.0, 1.0 / (w * l * l), w];
    let d = g * g + b * b;
    let dd: [f64; 4] = core::array::from_fn(|i| {
        let (x, y) = pair(&dg, &db, i);
        2.0 * g * x + 2.0 * b * y
    });
    let dre: [f64; 4] = core::array::from_fn(|i| {
        let (x, e) = pair(&dg, &dd, i);
        x / d - g * e / (d * d)
    });
    let dim: [f64; 4] = core::array::from_fn(|i| {
        let (y, e) = pair(&db, &dd, i);
        -y / d + b * e / (d * d)
    });
    polar(g / d, -b / d, dre, dim)
}

fn z_checked(
    shape: fn(&[f64; 4]) -> ([f64; 4], Jacobian),
    names: &[&'static str; 4],
    limits: &[Limit; 4],
    values: &[f64; 4],
    std_devs: &[f64; 4],
    correlation: Option<&[[f64; 4]; 4]>,
) -> Result<PropagatedSet<4, 4>, UncertainError> {
    propagate::check(std_devs, correlation, names)?;
    check_all(values, names, limits)?;
    let (out, jac) = shape(values);
    for x in out {
        result_ok(x)?;
    }
    for row in &jac {
        all_finite(row)?;
    }
    let warn = warning(values, std_devs, names, limits);
    let mut outputs = [Uncertain {
        value: 0.0,
        std_dev: 0.0,
        warning: warn,
    }; 4];
    for ((o, v), row) in outputs.iter_mut().zip(out).zip(&jac) {
        o.value = v;
        o.std_dev = propagate::std_dev(row, std_devs, correlation)?;
    }
    Ok(PropagatedSet {
        outputs,
        jacobian: jac,
    })
}

fn to_impedance(out: [f64; 4]) -> Impedance {
    Impedance {
        real: out[0],
        imag: out[1],
        magnitude: out[2],
        phase_rad: out[3],
    }
}

const ZS: [&str; 4] = ["frequency_hz", "r", "inductance_h", "capacitance_f"];
const ZS_L: [Limit; 4] = [POSITIVE, NOT_NEGATIVE, NOT_NEGATIVE, POSITIVE];
const ZP_L: [Limit; 4] = [POSITIVE, POSITIVE, POSITIVE, POSITIVE];

/// The impedance of a resistor, an inductor and a capacitor in series: `R + j (2 pi f L - 1 / (2 pi f C))`.
///
/// Units: hertz, ohm, henry, farad. Valid range: all finite; `frequency_hz` and `capacitance_f` above 0; `r` and
/// `inductance_h` not negative. At the resonance frequency the imaginary part is 0 and the magnitude is `r`.
///
/// # Errors
/// `Error::Invalid` naming the argument, or `result` when a result is not finite.
///
/// # Examples
/// ```
/// let z = ricemath_circuits::impedance_rlc_series(1000.0, 10.0, 0.0, 1e-6).unwrap();
/// assert_eq!(z.real, 10.0);
/// assert!((z.imag + 159.154_943_091_895_35).abs() < 1e-10);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.11), section 15.3. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#impedance_rlc_series`.
/// <!-- bib:end -->
pub fn impedance_rlc_series(
    frequency_hz: f64,
    r: f64,
    inductance_h: f64,
    capacitance_f: f64,
) -> Result<Impedance, Error> {
    let v = [frequency_hz, r, inductance_h, capacitance_f];
    check_all(&v, &ZS, &ZS_L)?;
    let (out, _) = z_series(&v);
    for x in out {
        result_ok(x)?;
    }
    Ok(to_impedance(out))
}

/// [`impedance_rlc_series`] with standard deviations, an optional correlation matrix and the Jacobian
/// (rows: real, imag, magnitude, phase; columns: the inputs).
///
/// # Errors
/// As the plain call, `BadStdDev`, `BadCorrelation`, or a derivative that is not finite (magnitude 0).
///
/// # Examples
/// ```
/// let p = ricemath_circuits::impedance_rlc_series_propagate(&[1000.0, 10.0, 0.01, 1e-6], &[0.0; 4], None).unwrap();
/// assert_eq!(p.jacobian[0], [0.0, 1.0, 0.0, 0.0]);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `impedance_rlc_series`.
/// <!-- bib:end -->
pub fn impedance_rlc_series_propagate(
    values: &[f64; 4],
    std_devs: &[f64; 4],
    correlation: Option<&[[f64; 4]; 4]>,
) -> Result<PropagatedSet<4, 4>, UncertainError> {
    z_checked(z_series, &ZS, &ZS_L, values, std_devs, correlation)
}

/// [`impedance_rlc_series`] for measured inputs: real, imag, magnitude and phase.
///
/// # Errors
/// As the `_propagate` form.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, impedance_rlc_series_u};
/// let m = Measured::exact;
/// let z = impedance_rlc_series_u(m(1000.0), m(10.0), m(0.01), m(1e-6)).unwrap();
/// assert_eq!(z[0].value, 10.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `impedance_rlc_series`.
/// <!-- bib:end -->
pub fn impedance_rlc_series_u(
    frequency_hz: Measured<f64>,
    r: Measured<f64>,
    inductance_h: Measured<f64>,
    capacitance_f: Measured<f64>,
) -> Result<[Uncertain<f64>; 4], UncertainError> {
    impedance_rlc_series_propagate(
        &[
            frequency_hz.value(),
            r.value(),
            inductance_h.value(),
            capacitance_f.value(),
        ],
        &[
            frequency_hz.std_dev(),
            r.std_dev(),
            inductance_h.std_dev(),
            capacitance_f.std_dev(),
        ],
        None,
    )
    .map(|p| p.outputs)
}

/// The impedance of a resistor, an inductor and a capacitor in parallel: `1 / (1 / R + j (2 pi f C - 1 / (2 pi f L)))`.
///
/// Units: hertz, ohm, henry, farad. Valid range: all finite and above 0. At the resonance frequency the
/// impedance is `r`.
///
/// # Errors
/// `Error::Invalid` naming the argument, or `result` when a result is not finite.
///
/// # Examples
/// ```
/// let z = ricemath_circuits::impedance_rlc_parallel(1000.0, 100.0, 0.01, 1e-6).unwrap();
/// assert!(z.magnitude < 100.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.11), section 15.3. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#impedance_rlc_parallel`.
/// <!-- bib:end -->
pub fn impedance_rlc_parallel(
    frequency_hz: f64,
    r: f64,
    inductance_h: f64,
    capacitance_f: f64,
) -> Result<Impedance, Error> {
    let v = [frequency_hz, r, inductance_h, capacitance_f];
    check_all(&v, &ZS, &ZP_L)?;
    let (out, _) = z_parallel(&v);
    for x in out {
        result_ok(x)?;
    }
    Ok(to_impedance(out))
}

/// [`impedance_rlc_parallel`] with standard deviations, an optional correlation matrix and the Jacobian.
///
/// # Errors
/// As [`impedance_rlc_series_propagate`].
///
/// # Examples
/// ```
/// let p = ricemath_circuits::impedance_rlc_parallel_propagate(&[1000.0, 100.0, 0.01, 1e-6], &[0.0; 4], None).unwrap();
/// assert!(p.jacobian[2][1] > 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `impedance_rlc_parallel`.
/// <!-- bib:end -->
pub fn impedance_rlc_parallel_propagate(
    values: &[f64; 4],
    std_devs: &[f64; 4],
    correlation: Option<&[[f64; 4]; 4]>,
) -> Result<PropagatedSet<4, 4>, UncertainError> {
    z_checked(z_parallel, &ZS, &ZP_L, values, std_devs, correlation)
}

/// [`impedance_rlc_parallel`] for measured inputs: real, imag, magnitude and phase.
///
/// # Errors
/// As the `_propagate` form.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, impedance_rlc_parallel_u};
/// let m = Measured::exact;
/// let z = impedance_rlc_parallel_u(m(1000.0), m(100.0), m(0.01), m(1e-6)).unwrap();
/// assert!(z[2].value < 100.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `impedance_rlc_parallel`.
/// <!-- bib:end -->
pub fn impedance_rlc_parallel_u(
    frequency_hz: Measured<f64>,
    r: Measured<f64>,
    inductance_h: Measured<f64>,
    capacitance_f: Measured<f64>,
) -> Result<[Uncertain<f64>; 4], UncertainError> {
    impedance_rlc_parallel_propagate(
        &[
            frequency_hz.value(),
            r.value(),
            inductance_h.value(),
            capacitance_f.value(),
        ],
        &[
            frequency_hz.std_dev(),
            r.std_dev(),
            inductance_h.std_dev(),
            capacitance_f.std_dev(),
        ],
        None,
    )
    .map(|p| p.outputs)
}

// ---- Time constants and charging ----------------------------------------------------------------------------

const RC: [&str; 2] = ["r", "c"];
const RC_L: [Limit; 2] = [POSITIVE, POSITIVE];

fn tau_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] * v[1])
}
fn tau_grad(v: &[f64; 2]) -> [f64; 2] {
    [v[1], v[0]]
}

/// The time constant `R C` (second) of a resistor (ohm) and a capacitor (farad).
///
/// Valid range: both finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::rc_time_constant(1000.0, 1e-6).unwrap(), 1e-3);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.9), section 10.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#rc_time_constant`.
/// <!-- bib:end -->
pub fn rc_time_constant(r: f64, c: f64) -> Result<f64, Error> {
    check_all(&[r, c], &RC, &RC_L)?;
    tau_core(&[r, c])
}
forms!(
    rc_time_constant_u,
    rc_time_constant_propagate,
    rc_time_constant,
    tau_core,
    tau_grad,
    2,
    [r, c],
    RC,
    RC_L,
    ["1000.0", "1e-6"]
);

const RL: [&str; 2] = ["inductance_h", "r"];
const RL_L: [Limit; 2] = [POSITIVE, POSITIVE];

fn tau_rl_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] / v[1])
}
fn tau_rl_grad(v: &[f64; 2]) -> [f64; 2] {
    [1.0 / v[1], -v[0] / (v[1] * v[1])]
}

/// The time constant `L / R` (second) of an inductor (henry) and a resistor (ohm).
///
/// Valid range: both finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::rl_time_constant(0.01, 10.0).unwrap(), 1e-3);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (14.25), section 14.4. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#rl_time_constant`.
/// <!-- bib:end -->
pub fn rl_time_constant(inductance_h: f64, r: f64) -> Result<f64, Error> {
    check_all(&[inductance_h, r], &RL, &RL_L)?;
    tau_rl_core(&[inductance_h, r])
}
forms!(
    rl_time_constant_u,
    rl_time_constant_propagate,
    rl_time_constant,
    tau_rl_core,
    tau_rl_grad,
    2,
    [inductance_h, r],
    RL,
    RL_L,
    ["0.01", "10.0"]
);

const CH: [&str; 4] = ["v_in", "r", "c", "time_s"];
const CH_L: [Limit; 4] = [FREE, POSITIVE, POSITIVE, NOT_NEGATIVE];

fn charge_core(v: &[f64; 4]) -> Result<f64, Error> {
    result_ok(-v[0] * libm::expm1(-v[3] / (v[1] * v[2])))
}
fn charge_grad(v: &[f64; 4]) -> [f64; 4] {
    let tau = v[1] * v[2];
    let u = v[3] / tau;
    let e = libm::exp(-u);
    [
        -libm::expm1(-u),
        -v[0] * e * u / v[1],
        -v[0] * e * u / v[2],
        v[0] * e / tau,
    ]
}

/// The capacitor voltage `v_in (1 - exp(-t / (R C)))` (volt) while a capacitor charges from 0 V.
///
/// Units: volt, ohm, farad, second. Valid range: `v_in` finite; `r` and `c` above 0; `time_s` not negative.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let v = ricemath_circuits::rc_charge_voltage(5.0, 1000.0, 1e-6, 1e-3).unwrap();
/// assert!((v - 3.160_602_794_142_788).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.8), section 10.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#rc_charge_voltage`.
/// <!-- bib:end -->
pub fn rc_charge_voltage(v_in: f64, r: f64, c: f64, time_s: f64) -> Result<f64, Error> {
    check_all(&[v_in, r, c, time_s], &CH, &CH_L)?;
    charge_core(&[v_in, r, c, time_s])
}
forms!(
    rc_charge_voltage_u,
    rc_charge_voltage_propagate,
    rc_charge_voltage,
    charge_core,
    charge_grad,
    4,
    [v_in, r, c, time_s],
    CH,
    CH_L,
    ["5.0", "1000.0", "1e-6", "1e-3"]
);

fn discharge_core(v: &[f64; 4]) -> Result<f64, Error> {
    result_ok(v[0] * libm::exp(-v[3] / (v[1] * v[2])))
}
fn discharge_grad(v: &[f64; 4]) -> [f64; 4] {
    let tau = v[1] * v[2];
    let u = v[3] / tau;
    let e = libm::exp(-u);
    [e, v[0] * e * u / v[1], v[0] * e * u / v[2], -v[0] * e / tau]
}
const DI: [&str; 4] = ["v_start", "r", "c", "time_s"];

/// The capacitor voltage `v_start exp(-t / (R C))` (volt) while a capacitor discharges through a resistor.
///
/// Units: volt, ohm, farad, second. Valid range: `v_start` finite; `r` and `c` above 0; `time_s` not negative.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let v = ricemath_circuits::rc_discharge_voltage(5.0, 1000.0, 1e-6, 1e-3).unwrap();
/// assert!((v - 1.839_397_205_857_212).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.11), section 10.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#rc_discharge_voltage`.
/// <!-- bib:end -->
pub fn rc_discharge_voltage(v_start: f64, r: f64, c: f64, time_s: f64) -> Result<f64, Error> {
    check_all(&[v_start, r, c, time_s], &DI, &CH_L)?;
    discharge_core(&[v_start, r, c, time_s])
}
forms!(
    rc_discharge_voltage_u,
    rc_discharge_voltage_propagate,
    rc_discharge_voltage,
    discharge_core,
    discharge_grad,
    4,
    [v_start, r, c, time_s],
    DI,
    CH_L,
    ["5.0", "1000.0", "1e-6", "1e-3"]
);

const TV: [&str; 4] = ["v_in", "r", "c", "v_target"];
const TV_L: [Limit; 4] = [FREE, POSITIVE, POSITIVE, FREE];

fn ttv_core(v: &[f64; 4]) -> Result<f64, Error> {
    if v[0] == 0.0 {
        return Err(Error::invalid("v_in", "must not be 0"));
    }
    let q = v[3] / v[0];
    if !(0.0..1.0).contains(&q) {
        return Err(Error::invalid(
            "v_target",
            "must have the sign of v_in and a smaller magnitude",
        ));
    }
    result_ok(-v[1] * v[2] * libm::log1p(-q))
}
fn ttv_grad(v: &[f64; 4]) -> [f64; 4] {
    let tau = v[1] * v[2];
    let q = v[3] / v[0];
    let t = -tau * libm::log1p(-q);
    let k = tau / (1.0 - q);
    [-k * q / v[0], t / v[1], t / v[2], k / v[0]]
}

/// The time (second) for a capacitor that charges from 0 V to reach `v_target`: `-R C ln(1 - v_target / v_in)`.
///
/// Units: volt, ohm, farad, volt. Valid range: `v_in` finite and not 0; `r` and `c` above 0; `v_target` finite
/// with the sign of `v_in` (or 0) and a magnitude below `|v_in|`. The target `v_in` is never reached, so it is refused.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let t = ricemath_circuits::rc_time_to_voltage(5.0, 1000.0, 1e-6, 3.160_602_794_142_788).unwrap();
/// assert!((t - 1e-3).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.8), section 10.5. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#rc_time_to_voltage`.
/// <!-- bib:end -->
pub fn rc_time_to_voltage(v_in: f64, r: f64, c: f64, v_target: f64) -> Result<f64, Error> {
    check_all(&[v_in, r, c, v_target], &TV, &TV_L)?;
    ttv_core(&[v_in, r, c, v_target])
}
forms!(
    rc_time_to_voltage_u,
    rc_time_to_voltage_propagate,
    rc_time_to_voltage,
    ttv_core,
    ttv_grad,
    4,
    [v_in, r, c, v_target],
    TV,
    TV_L,
    ["5.0", "1000.0", "1e-6", "3.0"]
);

// ---- Cutoff frequency, gain and phase -----------------------------------------------------------------------

fn fc_rc_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(1.0 / (TAU * v[0] * v[1]))
}
fn fc_rc_grad(v: &[f64; 2]) -> [f64; 2] {
    let f = 1.0 / (TAU * v[0] * v[1]);
    [-f / v[0], -f / v[1]]
}

/// The cutoff frequency `1 / (2 pi R C)` (hertz) of an RC filter.
///
/// Valid range: `r` (ohm) and `c` (farad) finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let f = ricemath_circuits::rc_cutoff_hz(1000.0, 1e-6).unwrap();
/// assert!((f - 159.154_943_091_895_35).abs() < 1e-10);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.9), section 10.5. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#rc_cutoff_hz`.
/// <!-- bib:end -->
pub fn rc_cutoff_hz(r: f64, c: f64) -> Result<f64, Error> {
    check_all(&[r, c], &RC, &RC_L)?;
    fc_rc_core(&[r, c])
}
forms!(
    rc_cutoff_hz_u,
    rc_cutoff_hz_propagate,
    rc_cutoff_hz,
    fc_rc_core,
    fc_rc_grad,
    2,
    [r, c],
    RC,
    RC_L,
    ["1000.0", "1e-6"]
);

const RLC: [&str; 2] = ["r", "inductance_h"];

fn fc_rl_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] / (TAU * v[1]))
}
fn fc_rl_grad(v: &[f64; 2]) -> [f64; 2] {
    [1.0 / (TAU * v[1]), -v[0] / (TAU * v[1] * v[1])]
}

/// The cutoff frequency `R / (2 pi L)` (hertz) of an RL filter.
///
/// Valid range: `r` (ohm) and `inductance_h` (henry) finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let f = ricemath_circuits::rl_cutoff_hz(10.0, 0.01).unwrap();
/// assert!((f - 159.154_943_091_895_35).abs() < 1e-10);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (14.25), section 14.4. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#rl_cutoff_hz`.
/// <!-- bib:end -->
pub fn rl_cutoff_hz(r: f64, inductance_h: f64) -> Result<f64, Error> {
    check_all(&[r, inductance_h], &RLC, &RC_L)?;
    fc_rl_core(&[r, inductance_h])
}
forms!(
    rl_cutoff_hz_u,
    rl_cutoff_hz_propagate,
    rl_cutoff_hz,
    fc_rl_core,
    fc_rl_grad,
    2,
    [r, inductance_h],
    RLC,
    RC_L,
    ["10.0", "0.01"]
);

const FRC: [&str; 3] = ["frequency_hz", "r", "c"];
const FRC_L: [Limit; 3] = [NOT_NEGATIVE, POSITIVE, POSITIVE];

/// The normalised frequency `x = 2 pi f R C` and its derivatives by `f`, `r` and `c`.
fn xn(v: &[f64; 3]) -> Result<(f64, [f64; 3]), Error> {
    let x = result_ok(TAU * v[0] * v[1] * v[2])?;
    Ok((x, [TAU * v[1] * v[2], TAU * v[0] * v[2], TAU * v[0] * v[1]]))
}
fn scaled(d: f64, dx: [f64; 3]) -> [f64; 3] {
    [d * dx[0], d * dx[1], d * dx[2]]
}
fn root(x: f64) -> f64 {
    libm::sqrt(1.0 + x * x)
}

fn lp_gain_core(v: &[f64; 3]) -> Result<f64, Error> {
    let (x, _) = xn(v)?;
    Ok(1.0 / root(x))
}
fn lp_gain_grad(v: &[f64; 3]) -> [f64; 3] {
    let (x, dx) = xn(v).unwrap_or((0.0, [0.0; 3]));
    let s = root(x);
    scaled(-x / (s * s * s), dx)
}
fn hp_gain_core(v: &[f64; 3]) -> Result<f64, Error> {
    let (x, _) = xn(v)?;
    Ok(if x.is_infinite() { 1.0 } else { x / root(x) })
}
fn hp_gain_grad(v: &[f64; 3]) -> [f64; 3] {
    let (x, dx) = xn(v).unwrap_or((0.0, [0.0; 3]));
    let s = root(x);
    scaled(1.0 / (s * s * s), dx)
}
fn lp_phase_core(v: &[f64; 3]) -> Result<f64, Error> {
    let (x, _) = xn(v)?;
    Ok(-libm::atan(x))
}
fn lp_phase_grad(v: &[f64; 3]) -> [f64; 3] {
    let (x, dx) = xn(v).unwrap_or((0.0, [0.0; 3]));
    scaled(-1.0 / (1.0 + x * x), dx)
}
fn hp_phase_core(v: &[f64; 3]) -> Result<f64, Error> {
    let (x, _) = xn(v)?;
    Ok(FRAC_PI_2 - libm::atan(x))
}

/// The gain `1 / sqrt(1 + (f / fc)^2)` of an RC low-pass filter, a number from 0 to 1.
///
/// Valid range: `frequency_hz` (hertz) finite and not negative; `r` (ohm) and `c` (farad) above 0. At the
/// cutoff frequency the gain is `1 / sqrt(2)`.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let fc = ricemath_circuits::rc_cutoff_hz(1000.0, 1e-6).unwrap();
/// let g = ricemath_circuits::rc_lowpass_gain(fc, 1000.0, 1e-6).unwrap();
/// assert!((g - core::f64::consts::FRAC_1_SQRT_2).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.3), section 15.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#rc_lowpass_gain`.
/// <!-- bib:end -->
pub fn rc_lowpass_gain(frequency_hz: f64, r: f64, c: f64) -> Result<f64, Error> {
    check_all(&[frequency_hz, r, c], &FRC, &FRC_L)?;
    lp_gain_core(&[frequency_hz, r, c])
}
forms!(
    rc_lowpass_gain_u,
    rc_lowpass_gain_propagate,
    rc_lowpass_gain,
    lp_gain_core,
    lp_gain_grad,
    3,
    [frequency_hz, r, c],
    FRC,
    FRC_L,
    ["100.0", "1000.0", "1e-6"]
);

/// The gain `(f / fc) / sqrt(1 + (f / fc)^2)` of an RC high-pass filter, a number from 0 to 1.
///
/// Valid range as [`rc_lowpass_gain`]. At the cutoff frequency the gain is `1 / sqrt(2)`.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let fc = ricemath_circuits::rc_cutoff_hz(1000.0, 1e-6).unwrap();
/// let g = ricemath_circuits::rc_highpass_gain(fc, 1000.0, 1e-6).unwrap();
/// assert!((g - core::f64::consts::FRAC_1_SQRT_2).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.3), section 15.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#rc_highpass_gain`.
/// <!-- bib:end -->
pub fn rc_highpass_gain(frequency_hz: f64, r: f64, c: f64) -> Result<f64, Error> {
    check_all(&[frequency_hz, r, c], &FRC, &FRC_L)?;
    hp_gain_core(&[frequency_hz, r, c])
}
forms!(
    rc_highpass_gain_u,
    rc_highpass_gain_propagate,
    rc_highpass_gain,
    hp_gain_core,
    hp_gain_grad,
    3,
    [frequency_hz, r, c],
    FRC,
    FRC_L,
    ["100.0", "1000.0", "1e-6"]
);

/// The phase `-atan(f / fc)` (radian) of an RC low-pass filter, from 0 down to -pi/2.
///
/// Valid range as [`rc_lowpass_gain`]. At the cutoff frequency the phase is -pi/4.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let fc = ricemath_circuits::rc_cutoff_hz(1000.0, 1e-6).unwrap();
/// let p = ricemath_circuits::rc_lowpass_phase_rad(fc, 1000.0, 1e-6).unwrap();
/// assert!((p + core::f64::consts::FRAC_PI_4).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.3), section 15.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#rc_lowpass_phase_rad`.
/// <!-- bib:end -->
pub fn rc_lowpass_phase_rad(frequency_hz: f64, r: f64, c: f64) -> Result<f64, Error> {
    check_all(&[frequency_hz, r, c], &FRC, &FRC_L)?;
    lp_phase_core(&[frequency_hz, r, c])
}
forms!(
    rc_lowpass_phase_rad_u,
    rc_lowpass_phase_rad_propagate,
    rc_lowpass_phase_rad,
    lp_phase_core,
    lp_phase_grad,
    3,
    [frequency_hz, r, c],
    FRC,
    FRC_L,
    ["100.0", "1000.0", "1e-6"]
);

/// The phase `atan(fc / f)` (radian) of an RC high-pass filter, from pi/2 down to 0.
///
/// Valid range as [`rc_lowpass_gain`]. At the cutoff frequency the phase is pi/4.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let fc = ricemath_circuits::rc_cutoff_hz(1000.0, 1e-6).unwrap();
/// let p = ricemath_circuits::rc_highpass_phase_rad(fc, 1000.0, 1e-6).unwrap();
/// assert!((p - core::f64::consts::FRAC_PI_4).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.3), section 15.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#rc_highpass_phase_rad`.
/// <!-- bib:end -->
pub fn rc_highpass_phase_rad(frequency_hz: f64, r: f64, c: f64) -> Result<f64, Error> {
    check_all(&[frequency_hz, r, c], &FRC, &FRC_L)?;
    hp_phase_core(&[frequency_hz, r, c])
}
forms!(
    rc_highpass_phase_rad_u,
    rc_highpass_phase_rad_propagate,
    rc_highpass_phase_rad,
    hp_phase_core,
    lp_phase_grad,
    3,
    [frequency_hz, r, c],
    FRC,
    FRC_L,
    ["100.0", "1000.0", "1e-6"]
);

// ---- Resonance, quality factor and energy -------------------------------------------------------------------

const LC: [&str; 2] = ["inductance_h", "capacitance_f"];

fn lc_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(1.0 / (TAU * libm::sqrt(v[0] * v[1])))
}
fn lc_grad(v: &[f64; 2]) -> [f64; 2] {
    let f = 1.0 / (TAU * libm::sqrt(v[0] * v[1]));
    [-f / (2.0 * v[0]), -f / (2.0 * v[1])]
}

/// The resonance frequency `1 / (2 pi sqrt(L C))` (hertz).
///
/// Valid range: `inductance_h` (henry) and `capacitance_f` (farad) finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let f = ricemath_circuits::lc_resonance_hz(0.01, 1e-6).unwrap();
/// assert!((f - 1_591.549_430_918_953_4).abs() < 1e-9);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.17), section 15.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#lc_resonance_hz`.
/// <!-- bib:end -->
pub fn lc_resonance_hz(inductance_h: f64, capacitance_f: f64) -> Result<f64, Error> {
    check_all(&[inductance_h, capacitance_f], &LC, &RC_L)?;
    lc_core(&[inductance_h, capacitance_f])
}
forms!(
    lc_resonance_hz_u,
    lc_resonance_hz_propagate,
    lc_resonance_hz,
    lc_core,
    lc_grad,
    2,
    [inductance_h, capacitance_f],
    LC,
    RC_L,
    ["0.01", "1e-6"]
);

const QN: [&str; 3] = ["r", "inductance_h", "capacitance_f"];
const QN_L: [Limit; 3] = [POSITIVE, POSITIVE, POSITIVE];

fn qs_core(v: &[f64; 3]) -> Result<f64, Error> {
    result_ok(libm::sqrt(v[1] / v[2]) / v[0])
}
fn qs_grad(v: &[f64; 3]) -> [f64; 3] {
    let q = libm::sqrt(v[1] / v[2]) / v[0];
    [-q / v[0], q / (2.0 * v[1]), -q / (2.0 * v[2])]
}
fn qp_core(v: &[f64; 3]) -> Result<f64, Error> {
    result_ok(v[0] * libm::sqrt(v[2] / v[1]))
}
fn qp_grad(v: &[f64; 3]) -> [f64; 3] {
    let q = v[0] * libm::sqrt(v[2] / v[1]);
    [q / v[0], -q / (2.0 * v[1]), q / (2.0 * v[2])]
}

/// The quality factor `sqrt(L / C) / R` of a series RLC circuit, a number.
///
/// Valid range: `r` (ohm), `inductance_h` (henry) and `capacitance_f` (farad) finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let q = ricemath_circuits::quality_factor_series(10.0, 0.01, 1e-6).unwrap();
/// assert!((q - 10.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.19), section 15.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#quality_factor_series`.
/// <!-- bib:end -->
pub fn quality_factor_series(r: f64, inductance_h: f64, capacitance_f: f64) -> Result<f64, Error> {
    check_all(&[r, inductance_h, capacitance_f], &QN, &QN_L)?;
    qs_core(&[r, inductance_h, capacitance_f])
}
forms!(
    quality_factor_series_u,
    quality_factor_series_propagate,
    quality_factor_series,
    qs_core,
    qs_grad,
    3,
    [r, inductance_h, capacitance_f],
    QN,
    QN_L,
    ["10.0", "0.01", "1e-6"]
);

/// The quality factor `R sqrt(C / L)` of a parallel RLC circuit, a number.
///
/// Valid range as [`quality_factor_series`].
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let q = ricemath_circuits::quality_factor_parallel(1000.0, 0.01, 1e-6).unwrap();
/// assert!((q - 10.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.19), section 15.5. Read: direct. Role: see-also.
///
/// Method: `docs/methods/reactance.md#quality_factor_parallel`.
/// <!-- bib:end -->
pub fn quality_factor_parallel(
    r: f64,
    inductance_h: f64,
    capacitance_f: f64,
) -> Result<f64, Error> {
    check_all(&[r, inductance_h, capacitance_f], &QN, &QN_L)?;
    qp_core(&[r, inductance_h, capacitance_f])
}
forms!(
    quality_factor_parallel_u,
    quality_factor_parallel_propagate,
    quality_factor_parallel,
    qp_core,
    qp_grad,
    3,
    [r, inductance_h, capacitance_f],
    QN,
    QN_L,
    ["1000.0", "0.01", "1e-6"]
);

const BW: [&str; 2] = ["center_hz", "q"];

fn bw_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] / v[1])
}
fn bw_grad(v: &[f64; 2]) -> [f64; 2] {
    [1.0 / v[1], -v[0] / (v[1] * v[1])]
}

/// The bandwidth `center_hz / q` (hertz) of a resonant circuit.
///
/// Valid range: `center_hz` (hertz) and `q` (a number) finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::bandwidth_hz(1000.0, 10.0).unwrap(), 100.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (15.18), section 15.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#bandwidth_hz`.
/// <!-- bib:end -->
pub fn bandwidth_hz(center_hz: f64, q: f64) -> Result<f64, Error> {
    check_all(&[center_hz, q], &BW, &RC_L)?;
    bw_core(&[center_hz, q])
}
forms!(
    bandwidth_hz_u,
    bandwidth_hz_propagate,
    bandwidth_hz,
    bw_core,
    bw_grad,
    2,
    [center_hz, q],
    BW,
    RC_L,
    ["1000.0", "10.0"]
);

const EC: [&str; 2] = ["capacitance_f", "voltage"];
const EC_L: [Limit; 2] = [NOT_NEGATIVE, FREE];
const EL: [&str; 2] = ["inductance_h", "current"];

fn energy_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(0.5 * v[0] * v[1] * v[1])
}
fn energy_grad(v: &[f64; 2]) -> [f64; 2] {
    [0.5 * v[1] * v[1], v[0] * v[1]]
}

/// The energy `C V^2 / 2` (joule) in a capacitor of `capacitance_f` (farad) at `voltage` (volt).
///
/// Valid range: `capacitance_f` finite and not negative; `voltage` finite. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::capacitor_energy_j(1e-3, 10.0).unwrap(), 0.05);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (8.10), section 8.3. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#capacitor_energy_j`.
/// <!-- bib:end -->
pub fn capacitor_energy_j(capacitance_f: f64, voltage: f64) -> Result<f64, Error> {
    check_all(&[capacitance_f, voltage], &EC, &EC_L)?;
    energy_core(&[capacitance_f, voltage])
}
forms!(
    capacitor_energy_j_u,
    capacitor_energy_j_propagate,
    capacitor_energy_j,
    energy_core,
    energy_grad,
    2,
    [capacitance_f, voltage],
    EC,
    EC_L,
    ["1e-3", "10.0"]
);

/// The energy `L I^2 / 2` (joule) in an inductor of `inductance_h` (henry) at `current` (ampere).
///
/// Valid range: `inductance_h` finite and not negative; `current` finite. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::inductor_energy_j(0.01, 2.0).unwrap(), 0.02);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (14.20), section 14.3. Read: direct. Role: formula.
///
/// Method: `docs/methods/reactance.md#inductor_energy_j`.
/// <!-- bib:end -->
pub fn inductor_energy_j(inductance_h: f64, current: f64) -> Result<f64, Error> {
    check_all(&[inductance_h, current], &EL, &EC_L)?;
    energy_core(&[inductance_h, current])
}
forms!(
    inductor_energy_j_u,
    inductor_energy_j_propagate,
    inductor_energy_j,
    energy_core,
    energy_grad,
    2,
    [inductance_h, current],
    EL,
    EC_L,
    ["0.01", "2.0"]
);

// ---- The best RC pair for a cutoff frequency ----------------------------------------------------------------

/// The best pair `(r, c)` of series values for an RC cutoff frequency.
///
/// The capacitance `c` (farad) is a value of the series from `c_min_f` to `c_max_f`; the resistance `r` (ohm) is a
/// value of the series from 1e-12 to 1e15. The pair has the smallest relative error `|fc / frequency_hz - 1|` of the
/// cutoff `fc = 1 / (2 pi r c)`. Errors that differ by less than 1e-15 are equal; an equal error takes the smaller
/// `c`, then the smaller `r`. Valid range: `frequency_hz` finite and above 0; `0 < c_min_f <= c_max_f <= 1e15`.
/// A `_u` form is not given: the result is a step function of the frequency.
///
/// # Errors
/// `Error::Invalid` naming `frequency_hz`, `c_min_f` or `c_max_f`; `c_min_f` also when no series value lies
/// in the range.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, rc_pair_for_cutoff};
/// let (r, c) = rc_pair_for_cutoff(1000.0, Series::E12, 1e-7, 1e-6).unwrap();
/// assert!(r > 0.0 && (1e-7..=1e-6).contains(&c));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/reactance.md#rc_pair_for_cutoff`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn rc_pair_for_cutoff(
    frequency_hz: f64,
    series: Series,
    c_min_f: f64,
    c_max_f: f64,
) -> Result<(f64, f64), Error> {
    if !(frequency_hz.is_finite() && frequency_hz > 0.0) {
        return Err(Error::invalid("frequency_hz", "must be finite and above 0"));
    }
    if !(c_min_f.is_finite() && c_min_f > 0.0) {
        return Err(Error::invalid("c_min_f", "must be finite and above 0"));
    }
    if !(c_max_f.is_finite() && c_max_f >= c_min_f && c_max_f <= MAX_VALUE) {
        return Err(Error::invalid(
            "c_max_f",
            "must be finite, at least c_min_f and at most 1e15",
        ));
    }
    let mut best: Option<(f64, f64, f64)> = None; // error, c, r
    each_value(series, |c| {
        if c < c_min_f || c > c_max_f {
            return;
        }
        let ideal = 1.0 / (TAU * frequency_hz * c);
        if !ideal.is_finite() {
            return;
        }
        for r in neighbours(ideal.clamp(MIN_VALUE, MAX_VALUE), series)
            .into_iter()
            .flatten()
        {
            let err = (1.0 / (TAU * r * c * frequency_hz) - 1.0).abs();
            let better = match best {
                None => true,
                Some((be, bc, br)) => {
                    err < be - EQUAL
                        || ((err - be).abs() <= EQUAL
                            && (c, r)
                                .partial_cmp(&(bc, br))
                                .is_some_and(core::cmp::Ordering::is_lt))
                }
            };
            if better {
                best = Some((err, c, r));
            }
        }
    });
    best.map(|(_, c, r)| (r, c))
        .ok_or_else(|| Error::invalid("c_min_f", "leaves no series value from c_min_f to c_max_f"))
}

#[rustfmt::skip]
#[path = "generated/reactance.rs"]
mod forms;
pub use forms::*;
