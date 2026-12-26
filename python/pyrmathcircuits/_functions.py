"""One Python function for each C function. Written by tools/gen_python.py. Do not edit by hand."""
from __future__ import annotations

from fractions import Fraction
from typing import Any, Sequence, cast

from ._core import call, e_series_values as _e_series_values
from ._signatures import SIGNATURES as _SIGNATURES


def adc_code(v_in: float, v_ref: float, bits: int) -> int:
    """Calls `adc_code` of the Rust crate.

    Units: V, V, none -> code.
    Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24.

    Returns: int.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> adc_code(v_in=..., v_ref=..., bits=...)
    """
    return cast('int', call(_SIGNATURES['adc_code'], (v_in, v_ref, bits)))


def adc_voltage(code: int, v_ref: float, bits: int) -> float:
    """Calls `adc_voltage` of the Rust crate.

    Units: code, V, none -> V.
    Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> adc_voltage(code=..., v_ref=..., bits=...)
    """
    return cast('float', call(_SIGNATURES['adc_voltage'], (code, v_ref, bits)))


def adc_voltage_propagate(code: int, bits: int, values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `adc_voltage`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: code, V, none -> V.
    Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> adc_voltage_propagate(code=..., bits=..., values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['adc_voltage_propagate'], (code, bits, (values, std_devs, correlation))))


def adc_voltage_u(code: int, v_ref: tuple[float, float], bits: int) -> list[Any]:
    """Like `adc_voltage`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: code, V, none -> V.
    Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> adc_voltage_u(code=..., v_ref=..., bits=...)
    """
    return cast('list[Any]', call(_SIGNATURES['adc_voltage_u'], (code, v_ref, bits)))


def amplitude_ratio_from_db(db: float) -> float:
    """Calls `amplitude_ratio_from_db` of the Rust crate.

    Units: dB -> none.
    Valid input: db finite; result finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> amplitude_ratio_from_db(db=11.5367609758014)
        # about 3.77431
    """
    return cast('float', call(_SIGNATURES['amplitude_ratio_from_db'], (db,)))


def amplitude_ratio_from_db_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `amplitude_ratio_from_db`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: dB -> none.
    Valid input: db finite; result finite.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> amplitude_ratio_from_db_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['amplitude_ratio_from_db_propagate'], ((values, std_devs, correlation),)))


def amplitude_ratio_from_db_u(db: tuple[float, float]) -> list[Any]:
    """Like `amplitude_ratio_from_db`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: dB -> none.
    Valid input: db finite; result finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> amplitude_ratio_from_db_u(db=...)
    """
    return cast('list[Any]', call(_SIGNATURES['amplitude_ratio_from_db_u'], (db,)))


def awg_area_mm2(gauge: int) -> float:
    """Calls `awg_area_mm2` of the Rust crate.

    Units: mm^2.
    Valid input: gauge from -3 (4/0) to 60.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> awg_area_mm2(gauge=...)
    """
    return cast('float', call(_SIGNATURES['awg_area_mm2'], (gauge,)))


def awg_diameter_mm(gauge: int) -> float:
    """Calls `awg_diameter_mm` of the Rust crate.

    Units: mm.
    Valid input: gauge from -3 (4/0) to 60.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> awg_diameter_mm(gauge=...)
    """
    return cast('float', call(_SIGNATURES['awg_diameter_mm'], (gauge,)))


def awg_from_diameter_mm(diameter_mm: float) -> float:
    """Calls `awg_from_diameter_mm` of the Rust crate.

    Units: mm in, gauge number out.
    Valid input: finite, from the diameter of gauge 60 to that of gauge -3.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> awg_from_diameter_mm(diameter_mm=...)
    """
    return cast('float', call(_SIGNATURES['awg_from_diameter_mm'], (diameter_mm,)))


def awg_from_diameter_mm_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `awg_from_diameter_mm`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: mm in, gauge number out.
    Valid input: finite, from the diameter of gauge 60 to that of gauge -3.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> awg_from_diameter_mm_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['awg_from_diameter_mm_propagate'], ((values, std_devs, correlation),)))


def awg_from_diameter_mm_u(diameter_mm: tuple[float, float]) -> list[Any]:
    """Like `awg_from_diameter_mm`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: mm in, gauge number out.
    Valid input: finite, from the diameter of gauge 60 to that of gauge -3.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> awg_from_diameter_mm_u(diameter_mm=...)
    """
    return cast('list[Any]', call(_SIGNATURES['awg_from_diameter_mm_u'], (diameter_mm,)))


def bandwidth_hz(center_hz: float, q: float) -> float:
    """Calls `bandwidth_hz` of the Rust crate.

    Units: Hz, number -> Hz.
    Valid input: both finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> bandwidth_hz(center_hz=344183.2411654799, q=0.11186618348569054)
        # about 3.07674e+06
    """
    return cast('float', call(_SIGNATURES['bandwidth_hz'], (center_hz, q)))


def bandwidth_hz_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `bandwidth_hz`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, number -> Hz.
    Valid input: both finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> bandwidth_hz_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['bandwidth_hz_propagate'], ((values, std_devs, correlation),)))


def bandwidth_hz_u(center_hz: tuple[float, float], q: tuple[float, float]) -> list[Any]:
    """Like `bandwidth_hz`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, number -> Hz.
    Valid input: both finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> bandwidth_hz_u(center_hz=..., q=...)
    """
    return cast('list[Any]', call(_SIGNATURES['bandwidth_hz_u'], (center_hz, q)))


def battery_life_h(capacity_ah: float, current_a: float) -> float:
    """Calls `battery_life_h` of the Rust crate.

    Units: Ah, A -> h.
    Valid input: both above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> battery_life_h(capacity_ah=0.1254087541333676, current_a=2.9418921444602367e-06)
        # about 42628.6
    """
    return cast('float', call(_SIGNATURES['battery_life_h'], (capacity_ah, current_a)))


def battery_life_h_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `battery_life_h`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Ah, A -> h.
    Valid input: both above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> battery_life_h_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['battery_life_h_propagate'], ((values, std_devs, correlation),)))


def battery_life_h_u(capacity_ah: tuple[float, float], current_a: tuple[float, float]) -> list[Any]:
    """Like `battery_life_h`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Ah, A -> h.
    Valid input: both above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> battery_life_h_u(capacity_ah=..., current_a=...)
    """
    return cast('list[Any]', call(_SIGNATURES['battery_life_h_u'], (capacity_ah, current_a)))


def capacitor_energy_j(capacitance_f: float, voltage: float) -> float:
    """Calls `capacitor_energy_j` of the Rust crate.

    Units: F, V -> J.
    Valid input: capacitance finite and not negative; voltage finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitor_energy_j(capacitance_f=1.087384018648048e-08, voltage=0.8576841191412661)
        # about 3.99952e-09
    """
    return cast('float', call(_SIGNATURES['capacitor_energy_j'], (capacitance_f, voltage)))


def capacitor_energy_j_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `capacitor_energy_j`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: F, V -> J.
    Valid input: capacitance finite and not negative; voltage finite.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitor_energy_j_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['capacitor_energy_j_propagate'], ((values, std_devs, correlation),)))


def capacitor_energy_j_u(capacitance_f: tuple[float, float], voltage: tuple[float, float]) -> list[Any]:
    """Like `capacitor_energy_j`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: F, V -> J.
    Valid input: capacitance finite and not negative; voltage finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitor_energy_j_u(capacitance_f=..., voltage=...)
    """
    return cast('list[Any]', call(_SIGNATURES['capacitor_energy_j_u'], (capacitance_f, voltage)))


def capacitor_from_mark(text: str) -> float:
    """Calls `capacitor_from_mark` of the Rust crate.

    Units: picofarad.
    Valid input: 1 to 4 characters, digits and at most one of p, R, n, u.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitor_from_mark(text=...)
    """
    return cast('float', call(_SIGNATURES['capacitor_from_mark'], (text,)))


def capacitors_parallel(values: Sequence[float]) -> float:
    """Calls `capacitors_parallel` of the Rust crate.

    Units: farad.
    Valid input: at least one value; each finite and not negative.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitors_parallel(values=...)
    """
    return cast('float', call(_SIGNATURES['capacitors_parallel'], (values,)))


def capacitors_parallel_u(values: Sequence[tuple[float, float]]) -> list[Any]:
    """Like `capacitors_parallel`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: farad.
    Valid input: at least one value; each finite and not negative.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitors_parallel_u(values=...)
    """
    return cast('list[Any]', call(_SIGNATURES['capacitors_parallel_u'], (values,)))


def capacitors_series(values: Sequence[float]) -> float:
    """Calls `capacitors_series` of the Rust crate.

    Units: farad.
    Valid input: at least one value; each finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitors_series(values=...)
    """
    return cast('float', call(_SIGNATURES['capacitors_series'], (values,)))


def capacitors_series_u(values: Sequence[tuple[float, float]]) -> list[Any]:
    """Like `capacitors_series`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: farad.
    Valid input: at least one value; each finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> capacitors_series_u(values=...)
    """
    return cast('list[Any]', call(_SIGNATURES['capacitors_series_u'], (values,)))


def current_divider(i_in: float, r_branch: float, r_other: float) -> float:
    """Calls `current_divider` of the Rust crate.

    Units: A, ohm, ohm -> A.
    Valid input: i_in finite; resistances finite, not negative, not both 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> current_divider(i_in=-0.9681076954857035, r_branch=2.3396706372927834, r_other=36.706175311723094)
        # about -0.910098
    """
    return cast('float', call(_SIGNATURES['current_divider'], (i_in, r_branch, r_other)))


def current_divider_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `current_divider`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: A, ohm, ohm -> A.
    Valid input: i_in finite; resistances finite, not negative, not both 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> current_divider_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['current_divider_propagate'], ((values, std_devs, correlation),)))


def current_divider_u(i_in: tuple[float, float], r_branch: tuple[float, float], r_other: tuple[float, float]) -> list[Any]:
    """Like `current_divider`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: A, ohm, ohm -> A.
    Valid input: i_in finite; resistances finite, not negative, not both 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> current_divider_u(i_in=..., r_branch=..., r_other=...)
    """
    return cast('list[Any]', call(_SIGNATURES['current_divider_u'], (i_in, r_branch, r_other)))


def db_from_amplitude_ratio(ratio: float) -> float:
    """Calls `db_from_amplitude_ratio` of the Rust crate.

    Units: none -> dB.
    Valid input: ratio above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> db_from_amplitude_ratio(ratio=1.2440691005630522e-06)
        # about -118.103
    """
    return cast('float', call(_SIGNATURES['db_from_amplitude_ratio'], (ratio,)))


def db_from_amplitude_ratio_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `db_from_amplitude_ratio`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: none -> dB.
    Valid input: ratio above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> db_from_amplitude_ratio_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['db_from_amplitude_ratio_propagate'], ((values, std_devs, correlation),)))


def db_from_amplitude_ratio_u(ratio: tuple[float, float]) -> list[Any]:
    """Like `db_from_amplitude_ratio`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: none -> dB.
    Valid input: ratio above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> db_from_amplitude_ratio_u(ratio=...)
    """
    return cast('list[Any]', call(_SIGNATURES['db_from_amplitude_ratio_u'], (ratio,)))


def db_from_power_ratio(ratio: float) -> float:
    """Calls `db_from_power_ratio` of the Rust crate.

    Units: none -> dB.
    Valid input: ratio above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> db_from_power_ratio(ratio=0.0005591006212401645)
        # about -32.5251
    """
    return cast('float', call(_SIGNATURES['db_from_power_ratio'], (ratio,)))


def db_from_power_ratio_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `db_from_power_ratio`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: none -> dB.
    Valid input: ratio above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> db_from_power_ratio_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['db_from_power_ratio_propagate'], ((values, std_devs, correlation),)))


def db_from_power_ratio_u(ratio: tuple[float, float]) -> list[Any]:
    """Like `db_from_power_ratio`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: none -> dB.
    Valid input: ratio above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> db_from_power_ratio_u(ratio=...)
    """
    return cast('list[Any]', call(_SIGNATURES['db_from_power_ratio_u'], (ratio,)))


def dbm_from_watt(watt: float) -> float:
    """Calls `dbm_from_watt` of the Rust crate.

    Units: W -> dBm.
    Valid input: watt above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> dbm_from_watt(watt=0.06106952108856223)
        # about 17.8582
    """
    return cast('float', call(_SIGNATURES['dbm_from_watt'], (watt,)))


def dbm_from_watt_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `dbm_from_watt`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: W -> dBm.
    Valid input: watt above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> dbm_from_watt_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['dbm_from_watt_propagate'], ((values, std_devs, correlation),)))


def dbm_from_watt_u(watt: tuple[float, float]) -> list[Any]:
    """Like `dbm_from_watt`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: W -> dBm.
    Valid input: watt above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> dbm_from_watt_u(watt=...)
    """
    return cast('list[Any]', call(_SIGNATURES['dbm_from_watt_u'], (watt,)))


def delta_to_wye(r_ab: float, r_bc: float, r_ca: float) -> list[float]:
    """Calls `delta_to_wye` of the Rust crate.

    Units: ohm x3 -> ohm x3.
    Valid input: each resistance finite and above 0.

    Returns: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> delta_to_wye(r_ab=0.0289652915185589, r_bc=906.7509049944778, r_ca=130.22327203108446)
    """
    return cast('list[float]', call(_SIGNATURES['delta_to_wye'], (r_ab, r_bc, r_ca)))


def delta_to_wye_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `delta_to_wye`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm x3 -> ohm x3.
    Valid input: each resistance finite and above 0.

    Returns: list of: result: list of [value, std_dev, warning]; jacobian: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> delta_to_wye_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['delta_to_wye_propagate'], ((values, std_devs, correlation),)))


def delta_to_wye_u(r_ab: tuple[float, float], r_bc: tuple[float, float], r_ca: tuple[float, float]) -> list[list[Any]]:
    """Like `delta_to_wye`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm x3 -> ohm x3.
    Valid input: each resistance finite and above 0.

    Returns: list of [value, std_dev, warning].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> delta_to_wye_u(r_ab=..., r_bc=..., r_ca=...)
    """
    return cast('list[list[Any]]', call(_SIGNATURES['delta_to_wye_u'], (r_ab, r_bc, r_ca)))


def divider_best_pair(ratio: float, series: str, total_min: float, total_max: float) -> list[Any]:
    """Calls `divider_best_pair` of the Rust crate.

    Units: ohm.
    Valid input: ratio above 0 and below 1; 0 < total_min <= total_max <= 1e15.

    Returns: list of: top: float; bottom: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> divider_best_pair(ratio=..., series=..., total_min=..., total_max=...)
    """
    return cast('list[Any]', call(_SIGNATURES['divider_best_pair'], (ratio, series, total_min, total_max)))


def divider_from_e_series(v_in: float, v_out: float, series: str, total_min: float, total_max: float) -> list[float]:
    """Calls `divider_from_e_series` of the Rust crate.

    Units: V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source).
    Valid input: all finite; v_in above 0; v_out above 0 and below v_in; 0 < total_min <= total_max <= 1e15.

    Returns: [r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> divider_from_e_series(v_in=..., v_out=..., series=..., total_min=..., total_max=...)
    """
    return cast('list[float]', call(_SIGNATURES['divider_from_e_series'], (v_in, v_out, series, total_min, total_max)))


def e_series_above(value: float, series: str) -> float:
    """Calls `e_series_above` of the Rust crate.

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> e_series_above(value=..., series=...)
    """
    return cast('float', call(_SIGNATURES['e_series_above'], (value, series)))


def e_series_above_propagate(series: str, values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `e_series_above`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> e_series_above_propagate(series=..., values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['e_series_above_propagate'], (series, (values, std_devs, correlation))))


def e_series_above_u(value: tuple[float, float], series: str) -> list[Any]:
    """Like `e_series_above`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> e_series_above_u(value=..., series=...)
    """
    return cast('list[Any]', call(_SIGNATURES['e_series_above_u'], (value, series)))


def e_series_below(value: float, series: str) -> float:
    """Calls `e_series_below` of the Rust crate.

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> e_series_below(value=..., series=...)
    """
    return cast('float', call(_SIGNATURES['e_series_below'], (value, series)))


def e_series_below_propagate(series: str, values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `e_series_below`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> e_series_below_propagate(series=..., values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['e_series_below_propagate'], (series, (values, std_devs, correlation))))


def e_series_below_u(value: tuple[float, float], series: str) -> list[Any]:
    """Like `e_series_below`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> e_series_below_u(value=..., series=...)
    """
    return cast('list[Any]', call(_SIGNATURES['e_series_below_u'], (value, series)))


def identity(value: float) -> float:
    """Calls `identity` of the Rust crate.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> identity(value=...)
    """
    return cast('float', call(_SIGNATURES['identity'], (value,)))


def impedance_rlc_parallel(frequency_hz: float, r: float, inductance_h: float, capacitance_f: float) -> complex:
    """Calls `impedance_rlc_parallel` of the Rust crate.

    Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
    Valid input: all four above 0.

    Returns: complex (real, imag).
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> impedance_rlc_parallel(frequency_hz=58274.8875294549, r=157.43857802200708, inductance_h=0.00028918575530316644, capacitance_f=8.263486853464202e-06)
    """
    return cast('complex', call(_SIGNATURES['impedance_rlc_parallel'], (frequency_hz, r, inductance_h, capacitance_f)))


def impedance_rlc_parallel_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `impedance_rlc_parallel`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
    Valid input: all four above 0.

    Returns: list of: result: list of [value, std_dev, warning]; jacobian: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> impedance_rlc_parallel_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['impedance_rlc_parallel_propagate'], ((values, std_devs, correlation),)))


def impedance_rlc_parallel_u(frequency_hz: tuple[float, float], r: tuple[float, float], inductance_h: tuple[float, float], capacitance_f: tuple[float, float]) -> list[list[Any]]:
    """Like `impedance_rlc_parallel`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
    Valid input: all four above 0.

    Returns: list of [value, std_dev, warning].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> impedance_rlc_parallel_u(frequency_hz=..., r=..., inductance_h=..., capacitance_f=...)
    """
    return cast('list[list[Any]]', call(_SIGNATURES['impedance_rlc_parallel_u'], (frequency_hz, r, inductance_h, capacitance_f)))


def impedance_rlc_series(frequency_hz: float, r: float, inductance_h: float, capacitance_f: float) -> complex:
    """Calls `impedance_rlc_series` of the Rust crate.

    Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
    Valid input: frequency and capacitance above 0; r and inductance not negative.

    Returns: complex (real, imag).
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> impedance_rlc_series(frequency_hz=9186.440974952444, r=1049.174165990761, inductance_h=0.0735214618323661, capacitance_f=1.0387416068680933e-07)
    """
    return cast('complex', call(_SIGNATURES['impedance_rlc_series'], (frequency_hz, r, inductance_h, capacitance_f)))


def impedance_rlc_series_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `impedance_rlc_series`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
    Valid input: frequency and capacitance above 0; r and inductance not negative.

    Returns: list of: result: list of [value, std_dev, warning]; jacobian: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> impedance_rlc_series_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['impedance_rlc_series_propagate'], ((values, std_devs, correlation),)))


def impedance_rlc_series_u(frequency_hz: tuple[float, float], r: tuple[float, float], inductance_h: tuple[float, float], capacitance_f: tuple[float, float]) -> list[list[Any]]:
    """Like `impedance_rlc_series`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
    Valid input: frequency and capacitance above 0; r and inductance not negative.

    Returns: list of [value, std_dev, warning].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> impedance_rlc_series_u(frequency_hz=..., r=..., inductance_h=..., capacitance_f=...)
    """
    return cast('list[list[Any]]', call(_SIGNATURES['impedance_rlc_series_u'], (frequency_hz, r, inductance_h, capacitance_f)))


def inductor_energy_j(inductance_h: float, current: float) -> float:
    """Calls `inductor_energy_j` of the Rust crate.

    Units: H, A -> J.
    Valid input: inductance finite and not negative; current finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> inductor_energy_j(inductance_h=0.07409862859784098, current=0.0013108007589873452)
        # about 6.36581e-08
    """
    return cast('float', call(_SIGNATURES['inductor_energy_j'], (inductance_h, current)))


def inductor_energy_j_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `inductor_energy_j`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: H, A -> J.
    Valid input: inductance finite and not negative; current finite.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> inductor_energy_j_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['inductor_energy_j_propagate'], ((values, std_devs, correlation),)))


def inductor_energy_j_u(inductance_h: tuple[float, float], current: tuple[float, float]) -> list[Any]:
    """Like `inductor_energy_j`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: H, A -> J.
    Valid input: inductance finite and not negative; current finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> inductor_energy_j_u(inductance_h=..., current=...)
    """
    return cast('list[Any]', call(_SIGNATURES['inductor_energy_j_u'], (inductance_h, current)))


def is_e_series(value: float, series: str) -> bool:
    """Calls `is_e_series` of the Rust crate.

    Units: any unit.
    Valid input: any f64; false outside 1e-12 to 1e15.

    Returns: bool.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> is_e_series(value=..., series=...)
    """
    return cast('bool', call(_SIGNATURES['is_e_series'], (value, series)))


def lc_resonance_hz(inductance_h: float, capacitance_f: float) -> float:
    """Calls `lc_resonance_hz` of the Rust crate.

    Units: H, F -> Hz.
    Valid input: both finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> lc_resonance_hz(inductance_h=0.40095277826496045, capacitance_f=1.3433273681360338e-08)
        # about 2168.62
    """
    return cast('float', call(_SIGNATURES['lc_resonance_hz'], (inductance_h, capacitance_f)))


def lc_resonance_hz_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `lc_resonance_hz`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: H, F -> Hz.
    Valid input: both finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> lc_resonance_hz_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['lc_resonance_hz_propagate'], ((values, std_devs, correlation),)))


def lc_resonance_hz_u(inductance_h: tuple[float, float], capacitance_f: tuple[float, float]) -> list[Any]:
    """Like `lc_resonance_hz`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: H, F -> Hz.
    Valid input: both finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> lc_resonance_hz_u(inductance_h=..., capacitance_f=...)
    """
    return cast('list[Any]', call(_SIGNATURES['lc_resonance_hz_u'], (inductance_h, capacitance_f)))


def led_resistor(v_supply: float, v_forward: float, current_a: float) -> float:
    """Calls `led_resistor` of the Rust crate.

    Units: V, V, A -> ohm.
    Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> led_resistor(v_supply=21.58722293521695, v_forward=3.3556932302979234, current_a=0.04272395276582588)
        # about 426.729
    """
    return cast('float', call(_SIGNATURES['led_resistor'], (v_supply, v_forward, current_a)))


def led_resistor_from_e_series(v_supply: float, v_forward: float, current_a: float, leds_in_series: int, series: str) -> list[float]:
    """Calls `led_resistor_from_e_series` of the Rust crate.

    Units: V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio.
    Valid input: all finite; v_forward not negative; current_a above 0; leds_in_series 1 to 1000; leds_in_series times v_forward below v_supply.

    Returns: [exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> led_resistor_from_e_series(v_supply=..., v_forward=..., current_a=..., leds_in_series=..., series=...)
    """
    return cast('list[float]', call(_SIGNATURES['led_resistor_from_e_series'], (v_supply, v_forward, current_a, leds_in_series, series)))


def led_resistor_power_w(v_supply: float, v_forward: float, current_a: float) -> float:
    """Calls `led_resistor_power_w` of the Rust crate.

    Units: V, V, A -> W.
    Valid input: as led_resistor.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> led_resistor_power_w(v_supply=12.315880551090324, v_forward=2.5471572792854156, current_a=0.06750065638697449)
        # about 0.659395
    """
    return cast('float', call(_SIGNATURES['led_resistor_power_w'], (v_supply, v_forward, current_a)))


def led_resistor_power_w_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `led_resistor_power_w`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, V, A -> W.
    Valid input: as led_resistor.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> led_resistor_power_w_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['led_resistor_power_w_propagate'], ((values, std_devs, correlation),)))


def led_resistor_power_w_u(v_supply: tuple[float, float], v_forward: tuple[float, float], current_a: tuple[float, float]) -> list[Any]:
    """Like `led_resistor_power_w`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, V, A -> W.
    Valid input: as led_resistor.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> led_resistor_power_w_u(v_supply=..., v_forward=..., current_a=...)
    """
    return cast('list[Any]', call(_SIGNATURES['led_resistor_power_w_u'], (v_supply, v_forward, current_a)))


def led_resistor_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `led_resistor`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, V, A -> ohm.
    Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> led_resistor_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['led_resistor_propagate'], ((values, std_devs, correlation),)))


def led_resistor_u(v_supply: tuple[float, float], v_forward: tuple[float, float], current_a: tuple[float, float]) -> list[Any]:
    """Like `led_resistor`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, V, A -> ohm.
    Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> led_resistor_u(v_supply=..., v_forward=..., current_a=...)
    """
    return cast('list[Any]', call(_SIGNATURES['led_resistor_u'], (v_supply, v_forward, current_a)))


def nearest_e_series(value: float, series: str) -> float:
    """Calls `nearest_e_series` of the Rust crate.

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> nearest_e_series(value=..., series=...)
    """
    return cast('float', call(_SIGNATURES['nearest_e_series'], (value, series)))


def nearest_e_series_propagate(series: str, values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `nearest_e_series`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> nearest_e_series_propagate(series=..., values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['nearest_e_series_propagate'], (series, (values, std_devs, correlation))))


def nearest_e_series_u(value: tuple[float, float], series: str) -> list[Any]:
    """Like `nearest_e_series`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: any unit of the part (ohm, farad, ...).
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> nearest_e_series_u(value=..., series=...)
    """
    return cast('list[Any]', call(_SIGNATURES['nearest_e_series_u'], (value, series)))


def ohms_law_current(voltage: float, resistance: float) -> float:
    """Calls `ohms_law_current` of the Rust crate.

    Units: V, ohm -> A.
    Valid input: voltage finite; resistance finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_current(voltage=549482.847171017, resistance=140.71379540506737)
        # about 3904.97
    """
    return cast('float', call(_SIGNATURES['ohms_law_current'], (voltage, resistance)))


def ohms_law_current_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `ohms_law_current`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm -> A.
    Valid input: voltage finite; resistance finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_current_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['ohms_law_current_propagate'], ((values, std_devs, correlation),)))


def ohms_law_current_u(voltage: tuple[float, float], resistance: tuple[float, float]) -> list[Any]:
    """Like `ohms_law_current`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm -> A.
    Valid input: voltage finite; resistance finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_current_u(voltage=..., resistance=...)
    """
    return cast('list[Any]', call(_SIGNATURES['ohms_law_current_u'], (voltage, resistance)))


def ohms_law_resistance(voltage: float, current: float) -> float:
    """Calls `ohms_law_resistance` of the Rust crate.

    Units: V, A -> ohm.
    Valid input: voltage finite; current finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_resistance(voltage=0.010829205778072113, current=53.708089706547185)
        # about 0.000201631
    """
    return cast('float', call(_SIGNATURES['ohms_law_resistance'], (voltage, current)))


def ohms_law_resistance_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `ohms_law_resistance`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, A -> ohm.
    Valid input: voltage finite; current finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_resistance_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['ohms_law_resistance_propagate'], ((values, std_devs, correlation),)))


def ohms_law_resistance_u(voltage: tuple[float, float], current: tuple[float, float]) -> list[Any]:
    """Like `ohms_law_resistance`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, A -> ohm.
    Valid input: voltage finite; current finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_resistance_u(voltage=..., current=...)
    """
    return cast('list[Any]', call(_SIGNATURES['ohms_law_resistance_u'], (voltage, current)))


def ohms_law_voltage(current: float, resistance: float) -> float:
    """Calls `ohms_law_voltage` of the Rust crate.

    Units: A, ohm -> V.
    Valid input: current finite; resistance finite and not negative; result finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_voltage(current=105296.68609402422, resistance=917015.0126097716)
        # about 9.65586e+10
    """
    return cast('float', call(_SIGNATURES['ohms_law_voltage'], (current, resistance)))


def ohms_law_voltage_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `ohms_law_voltage`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: A, ohm -> V.
    Valid input: current finite; resistance finite and not negative; result finite.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_voltage_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['ohms_law_voltage_propagate'], ((values, std_devs, correlation),)))


def ohms_law_voltage_u(current: tuple[float, float], resistance: tuple[float, float]) -> list[Any]:
    """Like `ohms_law_voltage`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: A, ohm -> V.
    Valid input: current finite; resistance finite and not negative; result finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> ohms_law_voltage_u(current=..., resistance=...)
    """
    return cast('list[Any]', call(_SIGNATURES['ohms_law_voltage_u'], (current, resistance)))


def opamp_bandwidth_hz(gain_bandwidth_hz: float, noise_gain: float) -> float:
    """Calls `opamp_bandwidth_hz` of the Rust crate.

    Units: Hz, none -> Hz.
    Valid input: both above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_bandwidth_hz(gain_bandwidth_hz=129112.20634776208, noise_gain=599.9585053237778)
        # about 215.202
    """
    return cast('float', call(_SIGNATURES['opamp_bandwidth_hz'], (gain_bandwidth_hz, noise_gain)))


def opamp_bandwidth_hz_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `opamp_bandwidth_hz`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, none -> Hz.
    Valid input: both above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_bandwidth_hz_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_bandwidth_hz_propagate'], ((values, std_devs, correlation),)))


def opamp_bandwidth_hz_u(gain_bandwidth_hz: tuple[float, float], noise_gain: tuple[float, float]) -> list[Any]:
    """Like `opamp_bandwidth_hz`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, none -> Hz.
    Valid input: both above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_bandwidth_hz_u(gain_bandwidth_hz=..., noise_gain=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_bandwidth_hz_u'], (gain_bandwidth_hz, noise_gain)))


def opamp_gain_inverting(r_f: float, r_in: float) -> float:
    """Calls `opamp_gain_inverting` of the Rust crate.

    Units: ohm, ohm -> none.
    Valid input: r_f not negative; r_in above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_gain_inverting(r_f=26856.925289506224, r_in=194.263739298426)
        # about -138.25
    """
    return cast('float', call(_SIGNATURES['opamp_gain_inverting'], (r_f, r_in)))


def opamp_gain_inverting_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `opamp_gain_inverting`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, ohm -> none.
    Valid input: r_f not negative; r_in above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_gain_inverting_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_gain_inverting_propagate'], ((values, std_devs, correlation),)))


def opamp_gain_inverting_u(r_f: tuple[float, float], r_in: tuple[float, float]) -> list[Any]:
    """Like `opamp_gain_inverting`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, ohm -> none.
    Valid input: r_f not negative; r_in above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_gain_inverting_u(r_f=..., r_in=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_gain_inverting_u'], (r_f, r_in)))


def opamp_gain_noninverting(r_f: float, r_g: float) -> float:
    """Calls `opamp_gain_noninverting` of the Rust crate.

    Units: ohm, ohm -> none.
    Valid input: r_f not negative; r_g above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_gain_noninverting(r_f=3309.231484229686, r_g=1395.508932359904)
        # about 3.37134
    """
    return cast('float', call(_SIGNATURES['opamp_gain_noninverting'], (r_f, r_g)))


def opamp_gain_noninverting_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `opamp_gain_noninverting`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, ohm -> none.
    Valid input: r_f not negative; r_g above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_gain_noninverting_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_gain_noninverting_propagate'], ((values, std_devs, correlation),)))


def opamp_gain_noninverting_u(r_f: tuple[float, float], r_g: tuple[float, float]) -> list[Any]:
    """Like `opamp_gain_noninverting`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, ohm -> none.
    Valid input: r_f not negative; r_g above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_gain_noninverting_u(r_f=..., r_g=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_gain_noninverting_u'], (r_f, r_g)))


def opamp_output_difference(gain: float, v_plus: float, v_minus: float) -> float:
    """Calls `opamp_output_difference` of the Rust crate.

    Units: none, V, V -> V.
    Valid input: all finite; result finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_output_difference(gain=1.6646640892243072, v_plus=-0.929522533266895, v_minus=-0.8310721952742459)
        # about -0.163887
    """
    return cast('float', call(_SIGNATURES['opamp_output_difference'], (gain, v_plus, v_minus)))


def opamp_output_difference_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `opamp_output_difference`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: none, V, V -> V.
    Valid input: all finite; result finite.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_output_difference_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_output_difference_propagate'], ((values, std_devs, correlation),)))


def opamp_output_difference_u(gain: tuple[float, float], v_plus: tuple[float, float], v_minus: tuple[float, float]) -> list[Any]:
    """Like `opamp_output_difference`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: none, V, V -> V.
    Valid input: all finite; result finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> opamp_output_difference_u(gain=..., v_plus=..., v_minus=...)
    """
    return cast('list[Any]', call(_SIGNATURES['opamp_output_difference_u'], (gain, v_plus, v_minus)))


def parallel(values: Sequence[float]) -> float:
    """Calls `parallel` of the Rust crate.

    Units: ohm.
    Valid input: at least one value; each finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> parallel(values=...)
    """
    return cast('float', call(_SIGNATURES['parallel'], (values,)))


def parallel_exact(values: Sequence[int]) -> Fraction:
    """Calls `parallel_exact` of the Rust crate.

    Units: any unit of the integers -> (numerator, denominator).
    Valid input: at least one value; each above 0; the fraction fits in u64.

    Returns: fractions.Fraction (the exact value).
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> parallel_exact(values=...)
    """
    return cast('Fraction', call(_SIGNATURES['parallel_exact'], (values,)))


def parallel_u(values: Sequence[tuple[float, float]]) -> list[Any]:
    """Like `parallel`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm.
    Valid input: at least one value; each finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> parallel_u(values=...)
    """
    return cast('list[Any]', call(_SIGNATURES['parallel_u'], (values,)))


def power_from_current(current: float, resistance: float) -> float:
    """Calls `power_from_current` of the Rust crate.

    Units: A, ohm -> W.
    Valid input: current finite; resistance finite and not negative.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_from_current(current=-0.007226515923387539, resistance=514.4856089584478)
        # about 0.0268677
    """
    return cast('float', call(_SIGNATURES['power_from_current'], (current, resistance)))


def power_from_current_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `power_from_current`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: A, ohm -> W.
    Valid input: current finite; resistance finite and not negative.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_from_current_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['power_from_current_propagate'], ((values, std_devs, correlation),)))


def power_from_current_u(current: tuple[float, float], resistance: tuple[float, float]) -> list[Any]:
    """Like `power_from_current`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: A, ohm -> W.
    Valid input: current finite; resistance finite and not negative.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_from_current_u(current=..., resistance=...)
    """
    return cast('list[Any]', call(_SIGNATURES['power_from_current_u'], (current, resistance)))


def power_from_voltage(voltage: float, resistance: float) -> float:
    """Calls `power_from_voltage` of the Rust crate.

    Units: V, ohm -> W.
    Valid input: voltage finite; resistance finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_from_voltage(voltage=387.91979033013814, resistance=16.3975606367524)
        # about 9177.08
    """
    return cast('float', call(_SIGNATURES['power_from_voltage'], (voltage, resistance)))


def power_from_voltage_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `power_from_voltage`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm -> W.
    Valid input: voltage finite; resistance finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_from_voltage_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['power_from_voltage_propagate'], ((values, std_devs, correlation),)))


def power_from_voltage_u(voltage: tuple[float, float], resistance: tuple[float, float]) -> list[Any]:
    """Like `power_from_voltage`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm -> W.
    Valid input: voltage finite; resistance finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_from_voltage_u(voltage=..., resistance=...)
    """
    return cast('list[Any]', call(_SIGNATURES['power_from_voltage_u'], (voltage, resistance)))


def power_ratio_from_db(db: float) -> float:
    """Calls `power_ratio_from_db` of the Rust crate.

    Units: dB -> none.
    Valid input: db finite; result finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_ratio_from_db(db=-12.736375555987614)
        # about 0.0532553
    """
    return cast('float', call(_SIGNATURES['power_ratio_from_db'], (db,)))


def power_ratio_from_db_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `power_ratio_from_db`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: dB -> none.
    Valid input: db finite; result finite.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_ratio_from_db_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['power_ratio_from_db_propagate'], ((values, std_devs, correlation),)))


def power_ratio_from_db_u(db: tuple[float, float]) -> list[Any]:
    """Like `power_ratio_from_db`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: dB -> none.
    Valid input: db finite; result finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> power_ratio_from_db_u(db=...)
    """
    return cast('list[Any]', call(_SIGNATURES['power_ratio_from_db_u'], (db,)))


def quality_factor_parallel(r: float, inductance_h: float, capacitance_f: float) -> float:
    """Calls `quality_factor_parallel` of the Rust crate.

    Units: ohm, H, F -> number.
    Valid input: all finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> quality_factor_parallel(r=2613.8021075231172, inductance_h=0.0004941535369864977, capacitance_f=1.6594559193161864e-06)
        # about 151.469
    """
    return cast('float', call(_SIGNATURES['quality_factor_parallel'], (r, inductance_h, capacitance_f)))


def quality_factor_parallel_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `quality_factor_parallel`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, H, F -> number.
    Valid input: all finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> quality_factor_parallel_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['quality_factor_parallel_propagate'], ((values, std_devs, correlation),)))


def quality_factor_parallel_u(r: tuple[float, float], inductance_h: tuple[float, float], capacitance_f: tuple[float, float]) -> list[Any]:
    """Like `quality_factor_parallel`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, H, F -> number.
    Valid input: all finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> quality_factor_parallel_u(r=..., inductance_h=..., capacitance_f=...)
    """
    return cast('list[Any]', call(_SIGNATURES['quality_factor_parallel_u'], (r, inductance_h, capacitance_f)))


def quality_factor_series(r: float, inductance_h: float, capacitance_f: float) -> float:
    """Calls `quality_factor_series` of the Rust crate.

    Units: ohm, H, F -> number.
    Valid input: all finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> quality_factor_series(r=19.22424274227747, inductance_h=2.437294567036155e-05, capacitance_f=2.998165895151421e-08)
        # about 1.48312
    """
    return cast('float', call(_SIGNATURES['quality_factor_series'], (r, inductance_h, capacitance_f)))


def quality_factor_series_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `quality_factor_series`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, H, F -> number.
    Valid input: all finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> quality_factor_series_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['quality_factor_series_propagate'], ((values, std_devs, correlation),)))


def quality_factor_series_u(r: tuple[float, float], inductance_h: tuple[float, float], capacitance_f: tuple[float, float]) -> list[Any]:
    """Like `quality_factor_series`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, H, F -> number.
    Valid input: all finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> quality_factor_series_u(r=..., inductance_h=..., capacitance_f=...)
    """
    return cast('list[Any]', call(_SIGNATURES['quality_factor_series_u'], (r, inductance_h, capacitance_f)))


def rc_charge_voltage(v_in: float, r: float, c: float, time_s: float) -> float:
    """Calls `rc_charge_voltage` of the Rust crate.

    Units: V, ohm, F, s -> V.
    Valid input: v_in finite; r and c above 0; time not negative.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_charge_voltage(v_in=0.5758286978909273, r=483.9225580541407, c=5.096873179999664e-08, time_s=0.00011341893033222928)
        # about 0.570031
    """
    return cast('float', call(_SIGNATURES['rc_charge_voltage'], (v_in, r, c, time_s)))


def rc_charge_voltage_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_charge_voltage`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm, F, s -> V.
    Valid input: v_in finite; r and c above 0; time not negative.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_charge_voltage_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_charge_voltage_propagate'], ((values, std_devs, correlation),)))


def rc_charge_voltage_u(v_in: tuple[float, float], r: tuple[float, float], c: tuple[float, float], time_s: tuple[float, float]) -> list[Any]:
    """Like `rc_charge_voltage`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm, F, s -> V.
    Valid input: v_in finite; r and c above 0; time not negative.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_charge_voltage_u(v_in=..., r=..., c=..., time_s=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_charge_voltage_u'], (v_in, r, c, time_s)))


def rc_cutoff_hz(r: float, c: float) -> float:
    """Calls `rc_cutoff_hz` of the Rust crate.

    Units: ohm, F -> Hz.
    Valid input: r and c finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_cutoff_hz(r=10366.892469596512, c=2.7198401071996222e-11)
        # about 564453
    """
    return cast('float', call(_SIGNATURES['rc_cutoff_hz'], (r, c)))


def rc_cutoff_hz_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_cutoff_hz`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, F -> Hz.
    Valid input: r and c finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_cutoff_hz_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_cutoff_hz_propagate'], ((values, std_devs, correlation),)))


def rc_cutoff_hz_u(r: tuple[float, float], c: tuple[float, float]) -> list[Any]:
    """Like `rc_cutoff_hz`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, F -> Hz.
    Valid input: r and c finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_cutoff_hz_u(r=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_cutoff_hz_u'], (r, c)))


def rc_discharge_voltage(v_start: float, r: float, c: float, time_s: float) -> float:
    """Calls `rc_discharge_voltage` of the Rust crate.

    Units: V, ohm, F, s -> V.
    Valid input: v_start finite; r and c above 0; time not negative.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_discharge_voltage(v_start=2.3887474793994463, r=1010.5900344034848, c=2.6668400515201586e-07, time_s=0.0006365497968268964)
        # about 0.225119
    """
    return cast('float', call(_SIGNATURES['rc_discharge_voltage'], (v_start, r, c, time_s)))


def rc_discharge_voltage_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_discharge_voltage`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm, F, s -> V.
    Valid input: v_start finite; r and c above 0; time not negative.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_discharge_voltage_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_discharge_voltage_propagate'], ((values, std_devs, correlation),)))


def rc_discharge_voltage_u(v_start: tuple[float, float], r: tuple[float, float], c: tuple[float, float], time_s: tuple[float, float]) -> list[Any]:
    """Like `rc_discharge_voltage`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm, F, s -> V.
    Valid input: v_start finite; r and c above 0; time not negative.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_discharge_voltage_u(v_start=..., r=..., c=..., time_s=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_discharge_voltage_u'], (v_start, r, c, time_s)))


def rc_highpass_gain(frequency_hz: float, r: float, c: float) -> float:
    """Calls `rc_highpass_gain` of the Rust crate.

    Units: Hz, ohm, F -> number.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_highpass_gain(frequency_hz=355.38563607652424, r=384.94690632324813, c=1.7201250080015434e-07)
        # about 0.146266
    """
    return cast('float', call(_SIGNATURES['rc_highpass_gain'], (frequency_hz, r, c)))


def rc_highpass_gain_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_highpass_gain`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, ohm, F -> number.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_highpass_gain_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_highpass_gain_propagate'], ((values, std_devs, correlation),)))


def rc_highpass_gain_u(frequency_hz: tuple[float, float], r: tuple[float, float], c: tuple[float, float]) -> list[Any]:
    """Like `rc_highpass_gain`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, ohm, F -> number.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_highpass_gain_u(frequency_hz=..., r=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_highpass_gain_u'], (frequency_hz, r, c)))


def rc_highpass_phase_rad(frequency_hz: float, r: float, c: float) -> float:
    """Calls `rc_highpass_phase_rad` of the Rust crate.

    Units: Hz, ohm, F -> rad.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_highpass_phase_rad(frequency_hz=165.93066258480314, r=56074.92018312795, c=2.559337444670375e-07)
        # about 0.0667347
    """
    return cast('float', call(_SIGNATURES['rc_highpass_phase_rad'], (frequency_hz, r, c)))


def rc_highpass_phase_rad_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_highpass_phase_rad`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, ohm, F -> rad.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_highpass_phase_rad_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_highpass_phase_rad_propagate'], ((values, std_devs, correlation),)))


def rc_highpass_phase_rad_u(frequency_hz: tuple[float, float], r: tuple[float, float], c: tuple[float, float]) -> list[Any]:
    """Like `rc_highpass_phase_rad`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, ohm, F -> rad.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_highpass_phase_rad_u(frequency_hz=..., r=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_highpass_phase_rad_u'], (frequency_hz, r, c)))


def rc_lowpass_gain(frequency_hz: float, r: float, c: float) -> float:
    """Calls `rc_lowpass_gain` of the Rust crate.

    Units: Hz, ohm, F -> number.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_lowpass_gain(frequency_hz=17.139365029017572, r=3304.0216373577064, c=3.9690578928721246e-06)
        # about 0.577891
    """
    return cast('float', call(_SIGNATURES['rc_lowpass_gain'], (frequency_hz, r, c)))


def rc_lowpass_gain_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_lowpass_gain`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, ohm, F -> number.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_lowpass_gain_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_lowpass_gain_propagate'], ((values, std_devs, correlation),)))


def rc_lowpass_gain_u(frequency_hz: tuple[float, float], r: tuple[float, float], c: tuple[float, float]) -> list[Any]:
    """Like `rc_lowpass_gain`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, ohm, F -> number.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_lowpass_gain_u(frequency_hz=..., r=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_lowpass_gain_u'], (frequency_hz, r, c)))


def rc_lowpass_phase_rad(frequency_hz: float, r: float, c: float) -> float:
    """Calls `rc_lowpass_phase_rad` of the Rust crate.

    Units: Hz, ohm, F -> rad.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_lowpass_phase_rad(frequency_hz=5.410330573794889, r=17351.006632458066, c=2.982347606455243e-08)
        # about -0.017589
    """
    return cast('float', call(_SIGNATURES['rc_lowpass_phase_rad'], (frequency_hz, r, c)))


def rc_lowpass_phase_rad_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_lowpass_phase_rad`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, ohm, F -> rad.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_lowpass_phase_rad_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_lowpass_phase_rad_propagate'], ((values, std_devs, correlation),)))


def rc_lowpass_phase_rad_u(frequency_hz: tuple[float, float], r: tuple[float, float], c: tuple[float, float]) -> list[Any]:
    """Like `rc_lowpass_phase_rad`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, ohm, F -> rad.
    Valid input: frequency finite and not negative; r and c above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_lowpass_phase_rad_u(frequency_hz=..., r=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_lowpass_phase_rad_u'], (frequency_hz, r, c)))


def rc_pair_for_cutoff(frequency_hz: float, series: str, c_min_f: float, c_max_f: float) -> list[Any]:
    """Calls `rc_pair_for_cutoff` of the Rust crate.

    Units: Hz, series, F, F -> (ohm, F).
    Valid input: frequency above 0; 0 < c_min_f <= c_max_f <= 1e15.

    Returns: list of: r: float; c: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_pair_for_cutoff(frequency_hz=..., series=..., c_min_f=..., c_max_f=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_pair_for_cutoff'], (frequency_hz, series, c_min_f, c_max_f)))


def rc_time_constant(r: float, c: float) -> float:
    """Calls `rc_time_constant` of the Rust crate.

    Units: ohm, F -> s.
    Valid input: r and c finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_time_constant(r=381.7417336588072, c=2.3399689611950055e-10)
        # about 8.93264e-08
    """
    return cast('float', call(_SIGNATURES['rc_time_constant'], (r, c)))


def rc_time_constant_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_time_constant`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, F -> s.
    Valid input: r and c finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_time_constant_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_time_constant_propagate'], ((values, std_devs, correlation),)))


def rc_time_constant_u(r: tuple[float, float], c: tuple[float, float]) -> list[Any]:
    """Like `rc_time_constant`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, F -> s.
    Valid input: r and c finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_time_constant_u(r=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_time_constant_u'], (r, c)))


def rc_time_to_voltage(v_in: float, r: float, c: float, v_target: float) -> float:
    """Calls `rc_time_to_voltage` of the Rust crate.

    Units: V, ohm, F, V -> s.
    Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_time_to_voltage(v_in=0.44724446466751766, r=3236.5919669604714, c=4.362762469029434e-06, v_target=0.42205847751045944)
        # about 0.0406221
    """
    return cast('float', call(_SIGNATURES['rc_time_to_voltage'], (v_in, r, c, v_target)))


def rc_time_to_voltage_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rc_time_to_voltage`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm, F, V -> s.
    Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_time_to_voltage_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_time_to_voltage_propagate'], ((values, std_devs, correlation),)))


def rc_time_to_voltage_u(v_in: tuple[float, float], r: tuple[float, float], c: tuple[float, float], v_target: tuple[float, float]) -> list[Any]:
    """Like `rc_time_to_voltage`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm, F, V -> s.
    Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rc_time_to_voltage_u(v_in=..., r=..., c=..., v_target=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rc_time_to_voltage_u'], (v_in, r, c, v_target)))


def reactance_capacitor(frequency_hz: float, capacitance_f: float) -> float:
    """Calls `reactance_capacitor` of the Rust crate.

    Units: Hz, F -> ohm.
    Valid input: frequency and capacitance finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> reactance_capacitor(frequency_hz=721320.4201790034, capacitance_f=3.580725133701327e-07)
        # about 0.616199
    """
    return cast('float', call(_SIGNATURES['reactance_capacitor'], (frequency_hz, capacitance_f)))


def reactance_capacitor_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `reactance_capacitor`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, F -> ohm.
    Valid input: frequency and capacitance finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> reactance_capacitor_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['reactance_capacitor_propagate'], ((values, std_devs, correlation),)))


def reactance_capacitor_u(frequency_hz: tuple[float, float], capacitance_f: tuple[float, float]) -> list[Any]:
    """Like `reactance_capacitor`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, F -> ohm.
    Valid input: frequency and capacitance finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> reactance_capacitor_u(frequency_hz=..., capacitance_f=...)
    """
    return cast('list[Any]', call(_SIGNATURES['reactance_capacitor_u'], (frequency_hz, capacitance_f)))


def reactance_inductor(frequency_hz: float, inductance_h: float) -> float:
    """Calls `reactance_inductor` of the Rust crate.

    Units: Hz, H -> ohm.
    Valid input: frequency and inductance finite and not negative.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> reactance_inductor(frequency_hz=3.319160894183645, inductance_h=0.12381391771971496)
        # about 2.58213
    """
    return cast('float', call(_SIGNATURES['reactance_inductor'], (frequency_hz, inductance_h)))


def reactance_inductor_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `reactance_inductor`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: Hz, H -> ohm.
    Valid input: frequency and inductance finite and not negative.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> reactance_inductor_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['reactance_inductor_propagate'], ((values, std_devs, correlation),)))


def reactance_inductor_u(frequency_hz: tuple[float, float], inductance_h: tuple[float, float]) -> list[Any]:
    """Like `reactance_inductor`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: Hz, H -> ohm.
    Valid input: frequency and inductance finite and not negative.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> reactance_inductor_u(frequency_hz=..., inductance_h=...)
    """
    return cast('list[Any]', call(_SIGNATURES['reactance_inductor_u'], (frequency_hz, inductance_h)))


def resistor_best_pair(value: float, series: str) -> list[Any]:
    """Calls `resistor_best_pair` of the Rust crate.

    Units: ohm.
    Valid input: value finite, from 1e-12 to 1e15.

    Returns: [kind ('single', 'series' or 'parallel'), first, second, value].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> resistor_best_pair(value=..., series=...)
    """
    return cast('list[Any]', call(_SIGNATURES['resistor_best_pair'], (value, series)))


def resistor_color_code(value: float, tolerance_percent: float, bands: int) -> list[str]:
    """Calls `resistor_color_code` of the Rust crate.

    Units: ohm, percent.
    Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.

    Returns: list of colour names.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> resistor_color_code(value=..., tolerance_percent=..., bands=...)
    """
    return cast('list[str]', call(_SIGNATURES['resistor_color_code'], (value, tolerance_percent, bands)))


def resistor_color_code_propagate(tolerance_percent: float, bands: int, values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `resistor_color_code`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, percent.
    Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.

    Returns: list of: colors: list of colour names; result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> resistor_color_code_propagate(tolerance_percent=..., bands=..., values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['resistor_color_code_propagate'], (tolerance_percent, bands, (values, std_devs, correlation))))


def resistor_color_code_u(value: tuple[float, float], tolerance_percent: float, bands: int) -> list[Any]:
    """Like `resistor_color_code`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, percent.
    Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.

    Returns: list of: colors: list of colour names; result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> resistor_color_code_u(value=..., tolerance_percent=..., bands=...)
    """
    return cast('list[Any]', call(_SIGNATURES['resistor_color_code_u'], (value, tolerance_percent, bands)))


def resistor_from_colors(bands: Sequence[str]) -> list[Any]:
    """Calls `resistor_from_colors` of the Rust crate.

    Units: ohm, percent, ppm per kelvin.
    Valid input: 3 to 6 bands; each colour fits its place; sixth band brown, red, orange or yellow.

    Returns: [value, tolerance_percent, temp_coeff_ppm or None].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> resistor_from_colors(bands=...)
    """
    return cast('list[Any]', call(_SIGNATURES['resistor_from_colors'], (bands,)))


def resistor_from_mark(text: str) -> float:
    """Calls `resistor_from_mark` of the Rust crate.

    Units: ohm.
    Valid input: 3 or 4 characters, digits and at most one of R, K, M.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> resistor_from_mark(text=...)
    """
    return cast('float', call(_SIGNATURES['resistor_from_mark'], (text,)))


def rl_cutoff_hz(r: float, inductance_h: float) -> float:
    """Calls `rl_cutoff_hz` of the Rust crate.

    Units: ohm, H -> Hz.
    Valid input: r and inductance finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rl_cutoff_hz(r=4.493723423491685, inductance_h=0.27494211352603115)
        # about 2.60127
    """
    return cast('float', call(_SIGNATURES['rl_cutoff_hz'], (r, inductance_h)))


def rl_cutoff_hz_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rl_cutoff_hz`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, H -> Hz.
    Valid input: r and inductance finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rl_cutoff_hz_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rl_cutoff_hz_propagate'], ((values, std_devs, correlation),)))


def rl_cutoff_hz_u(r: tuple[float, float], inductance_h: tuple[float, float]) -> list[Any]:
    """Like `rl_cutoff_hz`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, H -> Hz.
    Valid input: r and inductance finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rl_cutoff_hz_u(r=..., inductance_h=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rl_cutoff_hz_u'], (r, inductance_h)))


def rl_time_constant(inductance_h: float, r: float) -> float:
    """Calls `rl_time_constant` of the Rust crate.

    Units: H, ohm -> s.
    Valid input: inductance and r finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rl_time_constant(inductance_h=0.15541514358279532, r=1.572414985137464)
        # about 0.0988385
    """
    return cast('float', call(_SIGNATURES['rl_time_constant'], (inductance_h, r)))


def rl_time_constant_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `rl_time_constant`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: H, ohm -> s.
    Valid input: inductance and r finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rl_time_constant_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rl_time_constant_propagate'], ((values, std_devs, correlation),)))


def rl_time_constant_u(inductance_h: tuple[float, float], r: tuple[float, float]) -> list[Any]:
    """Like `rl_time_constant`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: H, ohm -> s.
    Valid input: inductance and r finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> rl_time_constant_u(inductance_h=..., r=...)
    """
    return cast('list[Any]', call(_SIGNATURES['rl_time_constant_u'], (inductance_h, r)))


def series(values: Sequence[float]) -> float:
    """Calls `series` of the Rust crate.

    Units: ohm.
    Valid input: at least one value; each finite and not negative; sum finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> series(values=...)
    """
    return cast('float', call(_SIGNATURES['series'], (values,)))


def series_tolerance_percent(series: str) -> float:
    """Calls `series_tolerance_percent` of the Rust crate.

    Units: percent.
    Valid input: every Series but E3.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> series_tolerance_percent(series=...)
    """
    return cast('float', call(_SIGNATURES['series_tolerance_percent'], (series,)))


def series_u(values: Sequence[tuple[float, float]]) -> list[Any]:
    """Like `series`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm.
    Valid input: at least one value; each finite and not negative; sum finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> series_u(values=...)
    """
    return cast('list[Any]', call(_SIGNATURES['series_u'], (values,)))


def timer_555_astable(ra: float, rb: float, c: float) -> list[float]:
    """Calls `timer_555_astable` of the Rust crate.

    Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
    Valid input: ra, rb and c finite and above 0.

    Returns: [time_high_s, time_low_s, period_s, frequency_hz, duty].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> timer_555_astable(ra=22991.2406265076, rb=659860.1415533979, c=3.7684057295188005e-07)
    """
    return cast('list[float]', call(_SIGNATURES['timer_555_astable'], (ra, rb, c)))


def timer_555_astable_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `timer_555_astable`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
    Valid input: ra, rb and c finite and above 0.

    Returns: list of: result: list of [value, std_dev, warning]; jacobian: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> timer_555_astable_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['timer_555_astable_propagate'], ((values, std_devs, correlation),)))


def timer_555_astable_u(ra: tuple[float, float], rb: tuple[float, float], c: tuple[float, float]) -> list[list[Any]]:
    """Like `timer_555_astable`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
    Valid input: ra, rb and c finite and above 0.

    Returns: list of [value, std_dev, warning].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> timer_555_astable_u(ra=..., rb=..., c=...)
    """
    return cast('list[list[Any]]', call(_SIGNATURES['timer_555_astable_u'], (ra, rb, c)))


def timer_555_monostable(r: float, c: float) -> float:
    """Calls `timer_555_monostable` of the Rust crate.

    Units: ohm, F -> s.
    Valid input: r and c finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> timer_555_monostable(r=6029.545004078133, c=1.8052092288717798e-07)
        # about 0.00119579
    """
    return cast('float', call(_SIGNATURES['timer_555_monostable'], (r, c)))


def timer_555_monostable_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `timer_555_monostable`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm, F -> s.
    Valid input: r and c finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> timer_555_monostable_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['timer_555_monostable_propagate'], ((values, std_devs, correlation),)))


def timer_555_monostable_u(r: tuple[float, float], c: tuple[float, float]) -> list[Any]:
    """Like `timer_555_monostable`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm, F -> s.
    Valid input: r and c finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> timer_555_monostable_u(r=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['timer_555_monostable_u'], (r, c)))


def timer_555_parts(frequency_hz: float, duty: float, series: str, c: float) -> list[Any]:
    """Calls `timer_555_parts` of the Rust crate.

    Units: Hz, none, series, F -> ohm, ohm.
    Valid input: frequency_hz and c above 0; duty above 1/2 and below 1.

    Returns: list of: ra: float; rb: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> timer_555_parts(frequency_hz=..., duty=..., series=..., c=...)
    """
    return cast('list[Any]', call(_SIGNATURES['timer_555_parts'], (frequency_hz, duty, series, c)))


def tolerance(value: float, percent: float) -> list[float]:
    """Calls `tolerance` of the Rust crate.

    Units: value in any unit; percent in percent.
    Valid input: value finite; percent finite and not negative.

    Returns: [value, std_dev].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> tolerance(value=..., percent=...)
    """
    return cast('list[float]', call(_SIGNATURES['tolerance'], (value, percent)))


def voltage_divider(v_in: float, r_top: float, r_bottom: float) -> float:
    """Calls `voltage_divider` of the Rust crate.

    Units: V, ohm, ohm -> V.
    Valid input: v_in finite; resistances finite, not negative, not both 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> voltage_divider(v_in=-857591.8173796142, r_top=4.565144820764146, r_bottom=3.641549892785962)
        # about -380539
    """
    return cast('float', call(_SIGNATURES['voltage_divider'], (v_in, r_top, r_bottom)))


def voltage_divider_loaded(v_in: float, r_top: float, r_bottom: float, r_load: float) -> float:
    """Calls `voltage_divider_loaded` of the Rust crate.

    Units: V, ohm, ohm, ohm -> V.
    Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> voltage_divider_loaded(v_in=-0.11822795490676204, r_top=0.011401444495026777, r_bottom=7.211547747500812, r_load=405511.5866735033)
        # about -0.118041
    """
    return cast('float', call(_SIGNATURES['voltage_divider_loaded'], (v_in, r_top, r_bottom, r_load)))


def voltage_divider_loaded_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `voltage_divider_loaded`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm, ohm, ohm -> V.
    Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> voltage_divider_loaded_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['voltage_divider_loaded_propagate'], ((values, std_devs, correlation),)))


def voltage_divider_loaded_u(v_in: tuple[float, float], r_top: tuple[float, float], r_bottom: tuple[float, float], r_load: tuple[float, float]) -> list[Any]:
    """Like `voltage_divider_loaded`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm, ohm, ohm -> V.
    Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> voltage_divider_loaded_u(v_in=..., r_top=..., r_bottom=..., r_load=...)
    """
    return cast('list[Any]', call(_SIGNATURES['voltage_divider_loaded_u'], (v_in, r_top, r_bottom, r_load)))


def voltage_divider_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `voltage_divider`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm, ohm -> V.
    Valid input: v_in finite; resistances finite, not negative, not both 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> voltage_divider_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['voltage_divider_propagate'], ((values, std_devs, correlation),)))


def voltage_divider_u(v_in: tuple[float, float], r_top: tuple[float, float], r_bottom: tuple[float, float]) -> list[Any]:
    """Like `voltage_divider`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm, ohm -> V.
    Valid input: v_in finite; resistances finite, not negative, not both 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> voltage_divider_u(v_in=..., r_top=..., r_bottom=...)
    """
    return cast('list[Any]', call(_SIGNATURES['voltage_divider_u'], (v_in, r_top, r_bottom)))


def watt_from_dbm(dbm: float) -> float:
    """Calls `watt_from_dbm` of the Rust crate.

    Units: dBm -> W.
    Valid input: dbm finite; result finite.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> watt_from_dbm(dbm=-4.7827599466587145)
        # about 0.000332448
    """
    return cast('float', call(_SIGNATURES['watt_from_dbm'], (dbm,)))


def watt_from_dbm_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `watt_from_dbm`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: dBm -> W.
    Valid input: dbm finite; result finite.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> watt_from_dbm_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['watt_from_dbm_propagate'], ((values, std_devs, correlation),)))


def watt_from_dbm_u(dbm: tuple[float, float]) -> list[Any]:
    """Like `watt_from_dbm`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: dBm -> W.
    Valid input: dbm finite; result finite.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> watt_from_dbm_u(dbm=...)
    """
    return cast('list[Any]', call(_SIGNATURES['watt_from_dbm_u'], (dbm,)))


def wheatstone_unknown(r1: float, r2: float, r3: float) -> float:
    """Calls `wheatstone_unknown` of the Rust crate.

    Units: ohm x3 -> ohm.
    Valid input: each resistance finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wheatstone_unknown(r1=266515.65142784675, r2=0.7779866800885463, r3=0.009189867743985126)
        # about 2.68262e-08
    """
    return cast('float', call(_SIGNATURES['wheatstone_unknown'], (r1, r2, r3)))


def wheatstone_unknown_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `wheatstone_unknown`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm x3 -> ohm.
    Valid input: each resistance finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wheatstone_unknown_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wheatstone_unknown_propagate'], ((values, std_devs, correlation),)))


def wheatstone_unknown_u(r1: tuple[float, float], r2: tuple[float, float], r3: tuple[float, float]) -> list[Any]:
    """Like `wheatstone_unknown`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm x3 -> ohm.
    Valid input: each resistance finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wheatstone_unknown_u(r1=..., r2=..., r3=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wheatstone_unknown_u'], (r1, r2, r3)))


def wheatstone_voltage(v_in: float, r1: float, r2: float, r3: float, r4: float) -> float:
    """Calls `wheatstone_voltage` of the Rust crate.

    Units: V, ohm x4 -> V.
    Valid input: v_in finite; each resistance finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wheatstone_voltage(v_in=0.3082459686355659, r1=6349.2678920159115, r2=32154.613637179795, r3=0.012207720951224332, r4=568002.6581994941)
        # about -0.29173
    """
    return cast('float', call(_SIGNATURES['wheatstone_voltage'], (v_in, r1, r2, r3, r4)))


def wheatstone_voltage_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `wheatstone_voltage`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: V, ohm x4 -> V.
    Valid input: v_in finite; each resistance finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wheatstone_voltage_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wheatstone_voltage_propagate'], ((values, std_devs, correlation),)))


def wheatstone_voltage_u(v_in: tuple[float, float], r1: tuple[float, float], r2: tuple[float, float], r3: tuple[float, float], r4: tuple[float, float]) -> list[Any]:
    """Like `wheatstone_voltage`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: V, ohm x4 -> V.
    Valid input: v_in finite; each resistance finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wheatstone_voltage_u(v_in=..., r1=..., r2=..., r3=..., r4=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wheatstone_voltage_u'], (v_in, r1, r2, r3, r4)))


def wire_resistance(length_m: float, area_m2: float, resistivity_ohm_m: float) -> float:
    """Calls `wire_resistance` of the Rust crate.

    Units: m, m^2, ohm m -> ohm.
    Valid input: length and resistivity finite and not negative; area finite and above 0.

    Returns: float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wire_resistance(length_m=..., area_m2=..., resistivity_ohm_m=...)
    """
    return cast('float', call(_SIGNATURES['wire_resistance'], (length_m, area_m2, resistivity_ohm_m)))


def wire_resistance_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `wire_resistance`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: m, m^2, ohm m -> ohm.
    Valid input: length and resistivity finite and not negative; area finite and above 0.

    Returns: list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wire_resistance_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wire_resistance_propagate'], ((values, std_devs, correlation),)))


def wire_resistance_u(length_m: tuple[float, float], area_m2: tuple[float, float], resistivity_ohm_m: tuple[float, float]) -> list[Any]:
    """Like `wire_resistance`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: m, m^2, ohm m -> ohm.
    Valid input: length and resistivity finite and not negative; area finite and above 0.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wire_resistance_u(length_m=..., area_m2=..., resistivity_ohm_m=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wire_resistance_u'], (length_m, area_m2, resistivity_ohm_m)))


def wire_voltage_drop(current_a: float, length_m: float, area_mm2: float, resistivity_ohm_m: float, v_supply: float, circuit: int) -> list[float]:
    """Calls `wire_voltage_drop` of the Rust crate.

    Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W.
    Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply.

    Returns: [resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wire_voltage_drop(current_a=..., length_m=..., area_mm2=..., resistivity_ohm_m=..., v_supply=..., circuit=...)
    """
    return cast('list[float]', call(_SIGNATURES['wire_voltage_drop'], (current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit)))


def wire_voltage_drop_u(current_a: tuple[float, float], length_m: tuple[float, float], area_mm2: tuple[float, float], resistivity_ohm_m: tuple[float, float], v_supply: tuple[float, float], circuit: int) -> list[Any]:
    """Like `wire_voltage_drop`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W.
    Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply.

    Returns: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration').
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wire_voltage_drop_u(current_a=..., length_m=..., area_mm2=..., resistivity_ohm_m=..., v_supply=..., circuit=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wire_voltage_drop_u'], (current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit)))


def wye_to_delta(r_a: float, r_b: float, r_c: float) -> list[float]:
    """Calls `wye_to_delta` of the Rust crate.

    Units: ohm x3 -> ohm x3.
    Valid input: each resistance finite and above 0.

    Returns: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wye_to_delta(r_a=1285.1163477029165, r_b=0.06885520807893324, r_c=604158.307567403)
    """
    return cast('list[float]', call(_SIGNATURES['wye_to_delta'], (r_a, r_b, r_c)))


def wye_to_delta_propagate(values: Sequence[float], std_devs: Sequence[float], correlation: Sequence[float] | Sequence[Sequence[float]] | None = None) -> list[Any]:
    """Like `wye_to_delta`, with a list of values, a list of standard deviations and an optional
    correlation matrix (row by row). Gives [result, gradient].

    Units: ohm x3 -> ohm x3.
    Valid input: each resistance finite and above 0.

    Returns: list of: result: list of [value, std_dev, warning]; jacobian: list of float.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wye_to_delta_propagate(values=..., std_devs=...)
    """
    return cast('list[Any]', call(_SIGNATURES['wye_to_delta_propagate'], ((values, std_devs, correlation),)))


def wye_to_delta_u(r_a: tuple[float, float], r_b: tuple[float, float], r_c: tuple[float, float]) -> list[list[Any]]:
    """Like `wye_to_delta`, but each input is a pair (value, std_dev) and the result has a spread.

    Units: ohm x3 -> ohm x3.
    Valid input: each resistance finite and above 0.

    Returns: list of [value, std_dev, warning].
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;
    CircuitsOverflowError (also an OverflowError) when a number does not fit.

    Example:
        >>> wye_to_delta_u(r_a=..., r_b=..., r_c=...)
    """
    return cast('list[list[Any]]', call(_SIGNATURES['wye_to_delta_u'], (r_a, r_b, r_c)))


def e_series_values(series: str) -> list[int]:
    """Calls `e_series_values` of the Rust crate: the values of a series as integers.

    Units: none (the values are the digits of the series, for example 100 to 999).

    Returns: list of int.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason.

    Example:
        >>> e_series_values(series="E12")
    """
    return _e_series_values(series)


__all__ = [
    'adc_code',
    'adc_voltage',
    'adc_voltage_propagate',
    'adc_voltage_u',
    'amplitude_ratio_from_db',
    'amplitude_ratio_from_db_propagate',
    'amplitude_ratio_from_db_u',
    'awg_area_mm2',
    'awg_diameter_mm',
    'awg_from_diameter_mm',
    'awg_from_diameter_mm_propagate',
    'awg_from_diameter_mm_u',
    'bandwidth_hz',
    'bandwidth_hz_propagate',
    'bandwidth_hz_u',
    'battery_life_h',
    'battery_life_h_propagate',
    'battery_life_h_u',
    'capacitor_energy_j',
    'capacitor_energy_j_propagate',
    'capacitor_energy_j_u',
    'capacitor_from_mark',
    'capacitors_parallel',
    'capacitors_parallel_u',
    'capacitors_series',
    'capacitors_series_u',
    'current_divider',
    'current_divider_propagate',
    'current_divider_u',
    'db_from_amplitude_ratio',
    'db_from_amplitude_ratio_propagate',
    'db_from_amplitude_ratio_u',
    'db_from_power_ratio',
    'db_from_power_ratio_propagate',
    'db_from_power_ratio_u',
    'dbm_from_watt',
    'dbm_from_watt_propagate',
    'dbm_from_watt_u',
    'delta_to_wye',
    'delta_to_wye_propagate',
    'delta_to_wye_u',
    'divider_best_pair',
    'divider_from_e_series',
    'e_series_above',
    'e_series_above_propagate',
    'e_series_above_u',
    'e_series_below',
    'e_series_below_propagate',
    'e_series_below_u',
    'e_series_values',
    'identity',
    'impedance_rlc_parallel',
    'impedance_rlc_parallel_propagate',
    'impedance_rlc_parallel_u',
    'impedance_rlc_series',
    'impedance_rlc_series_propagate',
    'impedance_rlc_series_u',
    'inductor_energy_j',
    'inductor_energy_j_propagate',
    'inductor_energy_j_u',
    'is_e_series',
    'lc_resonance_hz',
    'lc_resonance_hz_propagate',
    'lc_resonance_hz_u',
    'led_resistor',
    'led_resistor_from_e_series',
    'led_resistor_power_w',
    'led_resistor_power_w_propagate',
    'led_resistor_power_w_u',
    'led_resistor_propagate',
    'led_resistor_u',
    'nearest_e_series',
    'nearest_e_series_propagate',
    'nearest_e_series_u',
    'ohms_law_current',
    'ohms_law_current_propagate',
    'ohms_law_current_u',
    'ohms_law_resistance',
    'ohms_law_resistance_propagate',
    'ohms_law_resistance_u',
    'ohms_law_voltage',
    'ohms_law_voltage_propagate',
    'ohms_law_voltage_u',
    'opamp_bandwidth_hz',
    'opamp_bandwidth_hz_propagate',
    'opamp_bandwidth_hz_u',
    'opamp_gain_inverting',
    'opamp_gain_inverting_propagate',
    'opamp_gain_inverting_u',
    'opamp_gain_noninverting',
    'opamp_gain_noninverting_propagate',
    'opamp_gain_noninverting_u',
    'opamp_output_difference',
    'opamp_output_difference_propagate',
    'opamp_output_difference_u',
    'parallel',
    'parallel_exact',
    'parallel_u',
    'power_from_current',
    'power_from_current_propagate',
    'power_from_current_u',
    'power_from_voltage',
    'power_from_voltage_propagate',
    'power_from_voltage_u',
    'power_ratio_from_db',
    'power_ratio_from_db_propagate',
    'power_ratio_from_db_u',
    'quality_factor_parallel',
    'quality_factor_parallel_propagate',
    'quality_factor_parallel_u',
    'quality_factor_series',
    'quality_factor_series_propagate',
    'quality_factor_series_u',
    'rc_charge_voltage',
    'rc_charge_voltage_propagate',
    'rc_charge_voltage_u',
    'rc_cutoff_hz',
    'rc_cutoff_hz_propagate',
    'rc_cutoff_hz_u',
    'rc_discharge_voltage',
    'rc_discharge_voltage_propagate',
    'rc_discharge_voltage_u',
    'rc_highpass_gain',
    'rc_highpass_gain_propagate',
    'rc_highpass_gain_u',
    'rc_highpass_phase_rad',
    'rc_highpass_phase_rad_propagate',
    'rc_highpass_phase_rad_u',
    'rc_lowpass_gain',
    'rc_lowpass_gain_propagate',
    'rc_lowpass_gain_u',
    'rc_lowpass_phase_rad',
    'rc_lowpass_phase_rad_propagate',
    'rc_lowpass_phase_rad_u',
    'rc_pair_for_cutoff',
    'rc_time_constant',
    'rc_time_constant_propagate',
    'rc_time_constant_u',
    'rc_time_to_voltage',
    'rc_time_to_voltage_propagate',
    'rc_time_to_voltage_u',
    'reactance_capacitor',
    'reactance_capacitor_propagate',
    'reactance_capacitor_u',
    'reactance_inductor',
    'reactance_inductor_propagate',
    'reactance_inductor_u',
    'resistor_best_pair',
    'resistor_color_code',
    'resistor_color_code_propagate',
    'resistor_color_code_u',
    'resistor_from_colors',
    'resistor_from_mark',
    'rl_cutoff_hz',
    'rl_cutoff_hz_propagate',
    'rl_cutoff_hz_u',
    'rl_time_constant',
    'rl_time_constant_propagate',
    'rl_time_constant_u',
    'series',
    'series_tolerance_percent',
    'series_u',
    'timer_555_astable',
    'timer_555_astable_propagate',
    'timer_555_astable_u',
    'timer_555_monostable',
    'timer_555_monostable_propagate',
    'timer_555_monostable_u',
    'timer_555_parts',
    'tolerance',
    'voltage_divider',
    'voltage_divider_loaded',
    'voltage_divider_loaded_propagate',
    'voltage_divider_loaded_u',
    'voltage_divider_propagate',
    'voltage_divider_u',
    'watt_from_dbm',
    'watt_from_dbm_propagate',
    'watt_from_dbm_u',
    'wheatstone_unknown',
    'wheatstone_unknown_propagate',
    'wheatstone_unknown_u',
    'wheatstone_voltage',
    'wheatstone_voltage_propagate',
    'wheatstone_voltage_u',
    'wire_resistance',
    'wire_resistance_propagate',
    'wire_resistance_u',
    'wire_voltage_drop',
    'wire_voltage_drop_u',
    'wye_to_delta',
    'wye_to_delta_propagate',
    'wye_to_delta_u',
]
