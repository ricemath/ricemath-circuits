"""Written by tools/gen_python.py. Do not edit by hand."""
from typing import Any
from ._batch_core import call_batch

def ohms_law_voltage_batch(current: Any, resistance: Any, out: Any) -> None:
    """Write `ohms_law_voltage` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch('rm_circuits_ohms_law_voltage_batch', (current, resistance), out)


def voltage_divider_batch(v_in: Any, r_top: Any, r_bottom: Any, out: Any) -> None:
    """Write `voltage_divider` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch('rm_circuits_voltage_divider_batch', (v_in, r_top, r_bottom), out)


def rc_cutoff_hz_batch(r: Any, c: Any, out: Any) -> None:
    """Write `rc_cutoff_hz` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch('rm_circuits_rc_cutoff_hz_batch', (r, c), out)


def lc_resonance_hz_batch(inductance_h: Any, capacitance_f: Any, out: Any) -> None:
    """Write `lc_resonance_hz` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch('rm_circuits_lc_resonance_hz_batch', (inductance_h, capacitance_f), out)


def led_resistor_batch(v_supply: Any, v_forward: Any, current_a: Any, out: Any) -> None:
    """Write `led_resistor` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch('rm_circuits_led_resistor_batch', (v_supply, v_forward, current_a), out)


def db_from_power_ratio_batch(ratio: Any, out: Any) -> None:
    """Write `db_from_power_ratio` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch('rm_circuits_db_from_power_ratio_batch', (ratio,), out)


__all__ = ['ohms_law_voltage_batch', 'voltage_divider_batch', 'rc_cutoff_hz_batch', 'lc_resonance_hz_batch', 'led_resistor_batch', 'db_from_power_ratio_batch']
