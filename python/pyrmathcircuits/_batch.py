"""Written by tools/gen_python.py. Do not edit by hand."""
from ._batch_core import call_batch


def ohms_law_voltage_batch(current: object, resistance: object, out: object) -> None:
    """Write `ohms_law_voltage` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch("rm_circuits_ohms_law_voltage_batch", (current, resistance), out)


def voltage_divider_batch(v_in: object, r_top: object, r_bottom: object, out: object) -> None:
    """Write `voltage_divider` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch("rm_circuits_voltage_divider_batch", (v_in, r_top, r_bottom), out)


def rc_cutoff_hz_batch(r: object, c: object, out: object) -> None:
    """Write `rc_cutoff_hz` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch("rm_circuits_rc_cutoff_hz_batch", (r, c), out)


def lc_resonance_hz_batch(inductance_h: object, capacitance_f: object, out: object) -> None:
    """Write `lc_resonance_hz` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch("rm_circuits_lc_resonance_hz_batch", (inductance_h, capacitance_f), out)


def led_resistor_batch(v_supply: object, v_forward: object, current_a: object, out: object) -> None:
    """Write `led_resistor` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch("rm_circuits_led_resistor_batch", (v_supply, v_forward, current_a), out)


def db_from_power_ratio_batch(ratio: object, out: object) -> None:
    """Write `db_from_power_ratio` rows to a writable double buffer.

    Inputs accept double buffers, including read-only and strided buffers.
    Invalid rows get NaN; raises CircuitsBatchError with the first row index.
    Length errors leave out unchanged.
    """
    call_batch("rm_circuits_db_from_power_ratio_batch", (ratio,), out)


__all__ = [
    "db_from_power_ratio_batch",
    "lc_resonance_hz_batch",
    "led_resistor_batch",
    "ohms_law_voltage_batch",
    "rc_cutoff_hz_batch",
    "voltage_divider_batch",
]
