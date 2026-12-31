//! The table of worksheet functions that take and give numbers. Each row: the export name, the worksheet name, the
//! C function, the help text and the arguments (name, type, help). The C function has the same argument names.

use crate::{ArgInfo, Failure, Func, Xloper12, finish, guard, number, whole};
use core::ptr;
use ricemath_circuits_capi as capi;

/// Reads one argument as the type of the C function.
pub(crate) trait Arg: Sized {
    fn get(p: *const Xloper12, name: &'static str) -> Result<Self, Failure>;
}

impl Arg for f64 {
    fn get(p: *const Xloper12, name: &'static str) -> Result<Self, Failure> {
        number(p, name)
    }
}

impl Arg for i32 {
    fn get(p: *const Xloper12, name: &'static str) -> Result<Self, Failure> {
        whole(p, name)
    }
}

impl Arg for u32 {
    fn get(p: *const Xloper12, name: &'static str) -> Result<Self, Failure> {
        // Valid ADC codes and bit counts fit i32; reject other integers before the C call.
        u32::try_from(whole(p, name)?)
            .map_err(|_| crate::bad_value(name, "must be a nonnegative whole number"))
    }
}

macro_rules! functions {
    ($($sym:ident $name:literal $capi:ident $help:literal [$(($a:ident $t:ident $ah:literal)),+];)*) => {
        $(
            #[doc = $help]
            ///
            /// # Safety
            /// Each argument is null or points to a valid `Xloper12` that Excel owns.
            #[unsafe(no_mangle)]
            pub(crate) unsafe extern "system" fn $sym($($a: *const Xloper12),+) -> *mut Xloper12 {
                guard(|| {
                    $(let $a = <$t as Arg>::get($a, stringify!($a))?;)+
                    let mut out = Default::default();
                    let mut detail = capi::RmCircuitsDetail { kind: 0, argument: [0; 32], reason: [0; 96] };
                    // SAFETY: `out` and `detail` are live locals; the C function writes only through them.
                    let status = unsafe { capi::$capi($($a,)+ &raw mut out, &raw mut detail) };
                    finish(status, &detail, f64::from(out))
                })
            }
        )*

        /// The functions of numbers.
        pub static NUMERIC: &[Func] = &[
            $(Func {
                symbol: stringify!($sym),
                name: $name,
                help: $help,
                args: &[$(ArgInfo { name: stringify!($a), help: $ah }),+],
                call: {
                    unsafe fn call(args: &[*const Xloper12]) -> *mut Xloper12 {
                        let mut it = args.iter().copied();
                        // SAFETY: the caller of `Func::call` gives valid pointers or null.
                        unsafe { $sym($({ let _ = stringify!($a); it.next().unwrap_or(ptr::null()) }),+) }
                    }
                    call
                },
            },)*
        ];
    };
}

functions! {
    xll_adc_code "RM.CIRCUITS.ADC_CODE" rm_circuits_adc_code
        "Whole number code of an analog-to-digital converter."
        [(v_in f64 "Input voltage, from zero to the reference voltage"),
         (v_ref f64 "Reference voltage, above zero"), (bits u32 "Resolution in bits, 1 to 24")];
    xll_adc_voltage "RM.CIRCUITS.ADC_VOLTAGE" rm_circuits_adc_voltage
        "Voltage at the lower edge of an analog-to-digital converter code."
        [(code u32 "Whole number code, from zero to 2^bits - 1"),
         (v_ref f64 "Reference voltage, above zero"), (bits u32 "Resolution in bits, 1 to 24")];
    xll_is_e_series "RM.CIRCUITS.IS_E_SERIES" rm_circuits_is_e_series
        "One if the value belongs to the E series, otherwise zero."
        [(value f64 "Value to test"),
         (series i32 "Series code: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192")];
    xll_identity "RM.CIRCUITS.IDENTITY" rm_circuits_identity
        "Returns the input number unchanged; non-finite results give #NUM!."
        [(value f64 "A finite number")];

    xll_reactance_capacitor "RM.CIRCUITS.REACTANCE_CAPACITOR" rm_circuits_reactance_capacitor
        "Reactance of a capacitor in ohm: 1 / (2 pi f C)."
        [(frequency_hz f64 "Frequency in hertz"), (capacitance_f f64 "Capacitance in farad")];
    xll_reactance_inductor "RM.CIRCUITS.REACTANCE_INDUCTOR" rm_circuits_reactance_inductor
        "Reactance of an inductor in ohm: 2 pi f L."
        [(frequency_hz f64 "Frequency in hertz"), (inductance_h f64 "Inductance in henry")];
    xll_rc_time_constant "RM.CIRCUITS.RC_TIME_CONSTANT" rm_circuits_rc_time_constant
        "RC time constant in second."
        [(r f64 "Resistance in ohm"), (c f64 "Capacitance in farad")];
    xll_rl_time_constant "RM.CIRCUITS.RL_TIME_CONSTANT" rm_circuits_rl_time_constant
        "RL time constant in second: L / R."
        [(inductance_h f64 "Inductance in henry"), (r f64 "Resistance in ohm")];
    xll_rc_charge_voltage "RM.CIRCUITS.RC_CHARGE_VOLTAGE" rm_circuits_rc_charge_voltage
        "Voltage of a charging capacitor in volt, starting from 0 V."
        [(v_in f64 "Source voltage in volt"), (r f64 "Resistance in ohm"), (c f64 "Capacitance in farad"),
         (time_s f64 "Time in second")];
    xll_rc_discharge_voltage "RM.CIRCUITS.RC_DISCHARGE_VOLTAGE" rm_circuits_rc_discharge_voltage
        "Voltage of a discharging capacitor in volt."
        [(v_start f64 "Start voltage in volt"), (r f64 "Resistance in ohm"), (c f64 "Capacitance in farad"),
         (time_s f64 "Time in second")];
    xll_rc_time_to_voltage "RM.CIRCUITS.RC_TIME_TO_VOLTAGE" rm_circuits_rc_time_to_voltage
        "Time in second for a capacitor to charge from 0 V to a target voltage."
        [(v_in f64 "Source voltage in volt"), (r f64 "Resistance in ohm"), (c f64 "Capacitance in farad"),
         (v_target f64 "Target voltage in volt, below the source voltage")];
    xll_rc_cutoff_hz "RM.CIRCUITS.RC_CUTOFF_HZ" rm_circuits_rc_cutoff_hz
        "Cutoff frequency of an RC filter in hertz."
        [(r f64 "Resistance in ohm"), (c f64 "Capacitance in farad")];
    xll_rl_cutoff_hz "RM.CIRCUITS.RL_CUTOFF_HZ" rm_circuits_rl_cutoff_hz
        "Cutoff frequency of an RL filter in hertz."
        [(r f64 "Resistance in ohm"), (inductance_h f64 "Inductance in henry")];
    xll_rc_lowpass_gain "RM.CIRCUITS.RC_LOWPASS_GAIN" rm_circuits_rc_lowpass_gain
        "Gain of an RC low-pass filter (a ratio)."
        [(frequency_hz f64 "Frequency in hertz"), (r f64 "Resistance in ohm"), (c f64 "Capacitance in farad")];
    xll_rc_highpass_gain "RM.CIRCUITS.RC_HIGHPASS_GAIN" rm_circuits_rc_highpass_gain
        "Gain of an RC high-pass filter (a ratio)."
        [(frequency_hz f64 "Frequency in hertz"), (r f64 "Resistance in ohm"), (c f64 "Capacitance in farad")];
    xll_rc_lowpass_phase_rad "RM.CIRCUITS.RC_LOWPASS_PHASE_RAD" rm_circuits_rc_lowpass_phase_rad
        "Phase of an RC low-pass filter in radian (0 to -pi/2)."
        [(frequency_hz f64 "Frequency in hertz"), (r f64 "Resistance in ohm"), (c f64 "Capacitance in farad")];
    xll_rc_highpass_phase_rad "RM.CIRCUITS.RC_HIGHPASS_PHASE_RAD" rm_circuits_rc_highpass_phase_rad
        "Phase of an RC high-pass filter in radian (pi/2 to 0)."
        [(frequency_hz f64 "Frequency in hertz"), (r f64 "Resistance in ohm"), (c f64 "Capacitance in farad")];
    xll_lc_resonance_hz "RM.CIRCUITS.LC_RESONANCE_HZ" rm_circuits_lc_resonance_hz
        "Resonance frequency of an LC circuit in hertz."
        [(inductance_h f64 "Inductance in henry"), (capacitance_f f64 "Capacitance in farad")];
    xll_quality_factor_series "RM.CIRCUITS.QUALITY_FACTOR_SERIES" rm_circuits_quality_factor_series
        "Quality factor of a series RLC circuit (no unit)."
        [(r f64 "Resistance in ohm"), (inductance_h f64 "Inductance in henry"), (capacitance_f f64 "Capacitance in farad")];
    xll_quality_factor_parallel "RM.CIRCUITS.QUALITY_FACTOR_PARALLEL" rm_circuits_quality_factor_parallel
        "Quality factor of a parallel RLC circuit (no unit)."
        [(r f64 "Resistance in ohm"), (inductance_h f64 "Inductance in henry"), (capacitance_f f64 "Capacitance in farad")];
    xll_bandwidth_hz "RM.CIRCUITS.BANDWIDTH_HZ" rm_circuits_bandwidth_hz
        "Bandwidth in hertz: center frequency / Q."
        [(center_hz f64 "Center frequency in hertz"), (q f64 "Quality factor")];
    xll_capacitor_energy_j "RM.CIRCUITS.CAPACITOR_ENERGY_J" rm_circuits_capacitor_energy_j
        "Energy stored in a capacitor in joule."
        [(capacitance_f f64 "Capacitance in farad"), (voltage f64 "Voltage in volt")];
    xll_inductor_energy_j "RM.CIRCUITS.INDUCTOR_ENERGY_J" rm_circuits_inductor_energy_j
        "Energy stored in an inductor in joule."
        [(inductance_h f64 "Inductance in henry"), (current f64 "Current in ampere")];
    xll_ohms_law_voltage "RM.CIRCUITS.OHMS_LAW_VOLTAGE" rm_circuits_ohms_law_voltage
        "Voltage in volt: I R."
        [(current f64 "Current in ampere"), (resistance f64 "Resistance in ohm")];
    xll_ohms_law_current "RM.CIRCUITS.OHMS_LAW_CURRENT" rm_circuits_ohms_law_current
        "Current in ampere: V / R."
        [(voltage f64 "Voltage in volt"), (resistance f64 "Resistance in ohm, above 0")];
    xll_ohms_law_resistance "RM.CIRCUITS.OHMS_LAW_RESISTANCE" rm_circuits_ohms_law_resistance
        "Resistance in ohm: V / I."
        [(voltage f64 "Voltage in volt"), (current f64 "Current in ampere, above 0")];
    xll_power_from_voltage "RM.CIRCUITS.POWER_FROM_VOLTAGE" rm_circuits_power_from_voltage
        "Power in watt: V squared / R."
        [(voltage f64 "Voltage in volt"), (resistance f64 "Resistance in ohm")];
    xll_power_from_current "RM.CIRCUITS.POWER_FROM_CURRENT" rm_circuits_power_from_current
        "Power in watt: I squared R."
        [(current f64 "Current in ampere"), (resistance f64 "Resistance in ohm")];
    xll_voltage_divider "RM.CIRCUITS.VOLTAGE_DIVIDER" rm_circuits_voltage_divider
        "Output voltage of a divider in volt."
        [(v_in f64 "Input voltage in volt"), (r_top f64 "Top resistance in ohm"), (r_bottom f64 "Bottom resistance in ohm")];
    xll_voltage_divider_loaded "RM.CIRCUITS.VOLTAGE_DIVIDER_LOADED" rm_circuits_voltage_divider_loaded
        "Output voltage of a divider with a load across the bottom resistor, in volt."
        [(v_in f64 "Input voltage in volt"), (r_top f64 "Top resistance in ohm"), (r_bottom f64 "Bottom resistance in ohm"),
         (r_load f64 "Load resistance in ohm")];
    xll_current_divider "RM.CIRCUITS.CURRENT_DIVIDER" rm_circuits_current_divider
        "Current in one branch of a current divider, in ampere."
        [(i_in f64 "Input current in ampere"), (r_branch f64 "Resistance of the branch in ohm"),
         (r_other f64 "Resistance of the other branch in ohm")];
    xll_wheatstone_voltage "RM.CIRCUITS.WHEATSTONE_VOLTAGE" rm_circuits_wheatstone_voltage
        "Output voltage of a Wheatstone bridge in volt."
        [(v_in f64 "Supply voltage in volt"), (r1 f64 "Resistance 1 in ohm"), (r2 f64 "Resistance 2 in ohm"),
         (r3 f64 "Resistance 3 in ohm"), (r4 f64 "Resistance 4 in ohm")];
    xll_wheatstone_unknown "RM.CIRCUITS.WHEATSTONE_UNKNOWN" rm_circuits_wheatstone_unknown
        "Unknown resistance of a balanced Wheatstone bridge in ohm."
        [(r1 f64 "Resistance 1 in ohm"), (r2 f64 "Resistance 2 in ohm"), (r3 f64 "Resistance 3 in ohm")];
    xll_wire_resistance "RM.CIRCUITS.WIRE_RESISTANCE" rm_circuits_wire_resistance
        "Resistance of a wire in ohm: resistivity L / A."
        [(length_m f64 "Length in metre"), (area_m2 f64 "Cross-section area in square metre"),
         (resistivity_ohm_m f64 "Resistivity in ohm metre")];
    xll_awg_diameter_mm "RM.CIRCUITS.AWG_DIAMETER_MM" rm_circuits_awg_diameter_mm
        "Diameter of an AWG wire in millimetre."
        [(gauge i32 "AWG gauge, -3 (4/0) to 60")];
    xll_awg_area_mm2 "RM.CIRCUITS.AWG_AREA_MM2" rm_circuits_awg_area_mm2
        "Cross-section area of an AWG wire in square millimetre."
        [(gauge i32 "AWG gauge, -3 (4/0) to 60")];
    xll_awg_from_diameter_mm "RM.CIRCUITS.AWG_FROM_DIAMETER_MM" rm_circuits_awg_from_diameter_mm
        "AWG gauge of a wire diameter (may have a fraction)."
        [(diameter_mm f64 "Diameter in millimetre")];
    xll_nearest_e_series "RM.CIRCUITS.NEAREST_E_SERIES" rm_circuits_nearest_e_series
        "Standard value of an E series that is nearest by ratio."
        [(value f64 "Value, 1E-12 to 1E15"), (series i32 "Series code: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192")];
    xll_e_series_below "RM.CIRCUITS.E_SERIES_BELOW" rm_circuits_e_series_below
        "Largest standard value of an E series that is at most the value."
        [(value f64 "Value, 1E-12 to 1E15"), (series i32 "Series code: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192")];
    xll_e_series_above "RM.CIRCUITS.E_SERIES_ABOVE" rm_circuits_e_series_above
        "Smallest standard value of an E series that is at least the value."
        [(value f64 "Value, 1E-12 to 1E15"), (series i32 "Series code: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192")];
    xll_series_tolerance_percent "RM.CIRCUITS.SERIES_TOLERANCE_PERCENT" rm_circuits_series_tolerance_percent
        "Usual tolerance of an E series in percent."
        [(series i32 "Series code: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192")];
    xll_led_resistor "RM.CIRCUITS.LED_RESISTOR" rm_circuits_led_resistor
        "Series resistor for an LED in ohm."
        [(v_supply f64 "Supply voltage in volt"), (v_forward f64 "LED forward voltage in volt"),
         (current_a f64 "LED current in ampere")];
    xll_led_resistor_power_w "RM.CIRCUITS.LED_RESISTOR_POWER_W" rm_circuits_led_resistor_power_w
        "Heat in the LED resistor in watt."
        [(v_supply f64 "Supply voltage in volt"), (v_forward f64 "LED forward voltage in volt"),
         (current_a f64 "LED current in ampere")];
    xll_timer_555_monostable "RM.CIRCUITS.TIMER_555_MONOSTABLE" rm_circuits_timer_555_monostable
        "Pulse length of a 555 timer in monostable mode, in second."
        [(r f64 "Resistance in ohm"), (c f64 "Capacitance in farad")];
    xll_opamp_gain_inverting "RM.CIRCUITS.OPAMP_GAIN_INVERTING" rm_circuits_opamp_gain_inverting
        "Gain of an inverting amplifier (negative, no unit)."
        [(r_f f64 "Feedback resistance in ohm"), (r_in f64 "Input resistance in ohm")];
    xll_opamp_gain_noninverting "RM.CIRCUITS.OPAMP_GAIN_NONINVERTING" rm_circuits_opamp_gain_noninverting
        "Gain of a non-inverting amplifier (no unit)."
        [(r_f f64 "Feedback resistance in ohm"), (r_g f64 "Resistance to ground in ohm")];
    xll_opamp_output_difference "RM.CIRCUITS.OPAMP_OUTPUT_DIFFERENCE" rm_circuits_opamp_output_difference
        "Output of an amplifier in volt: gain (`v_plus` - `v_minus`), not clipped to the supply."
        [(gain f64 "Open-loop gain"), (v_plus f64 "Voltage at + input in volt"), (v_minus f64 "Voltage at - input in volt")];
    xll_opamp_bandwidth_hz "RM.CIRCUITS.OPAMP_BANDWIDTH_HZ" rm_circuits_opamp_bandwidth_hz
        "Bandwidth of an amplifier stage in hertz."
        [(gain_bandwidth_hz f64 "Gain-bandwidth product in hertz"), (noise_gain f64 "Noise gain")];
    xll_db_from_power_ratio "RM.CIRCUITS.DB_FROM_POWER_RATIO" rm_circuits_db_from_power_ratio
        "Decibel of a power ratio: 10 log10."
        [(ratio f64 "Power ratio, above 0")];
    xll_db_from_amplitude_ratio "RM.CIRCUITS.DB_FROM_AMPLITUDE_RATIO" rm_circuits_db_from_amplitude_ratio
        "Decibel of an amplitude ratio: 20 log10."
        [(ratio f64 "Amplitude ratio, above 0")];
    xll_power_ratio_from_db "RM.CIRCUITS.POWER_RATIO_FROM_DB" rm_circuits_power_ratio_from_db
        "Power ratio of a decibel value."
        [(db f64 "Decibel")];
    xll_amplitude_ratio_from_db "RM.CIRCUITS.AMPLITUDE_RATIO_FROM_DB" rm_circuits_amplitude_ratio_from_db
        "Amplitude ratio of a decibel value."
        [(db f64 "Decibel")];
    xll_dbm_from_watt "RM.CIRCUITS.DBM_FROM_WATT" rm_circuits_dbm_from_watt
        "Power in dBm (0 dBm is 1 mW)."
        [(watt f64 "Power in watt, above 0")];
    xll_watt_from_dbm "RM.CIRCUITS.WATT_FROM_DBM" rm_circuits_watt_from_dbm
        "Power in watt of a dBm value."
        [(dbm f64 "Power in dBm")];
    xll_battery_life_h "RM.CIRCUITS.BATTERY_LIFE_H" rm_circuits_battery_life_h
        "Ideal battery life in hour."
        [(capacity_ah f64 "Capacity in ampere hour"), (current_a f64 "Load current in ampere, above 0")];
}
