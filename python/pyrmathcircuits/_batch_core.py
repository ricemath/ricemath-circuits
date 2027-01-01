"""Buffer marshalling for caller-owned batch outputs."""

from __future__ import annotations

import ctypes
import struct
from typing import Any, cast

from ._core import _Detail, library
from .errors import CircuitsBatchError, make_error


def _buffer(value: object, *, writable: bool = False) -> memoryview:
    view = memoryview(cast("Any", value))
    if (
        view.ndim != 1
        or view.itemsize != ctypes.sizeof(ctypes.c_double)
        or view.format.lstrip("@=<>!") != "d"
    ):
        message = "expected a one-dimensional buffer of doubles"
        raise TypeError(message)
    if writable and view.readonly:
        message = "result buffer must be writable"
        raise TypeError(message)
    if writable and not view.c_contiguous and view.format != "d":
        message = "strided result buffers must use native double format"
        raise TypeError(message)
    return view


def call_batch(symbol: str, inputs: tuple[object, ...], out: object) -> None:
    """Call C once; copy buffer inputs so overlapping Python buffers are safe."""
    output = _buffer(out, writable=True)
    views = [_buffer(value) for value in inputs]
    if any(len(view) != len(output) for view in views):
        raise make_error(2, "inputs", "length differs from out")
    arrays = [
        (ctypes.c_double * max(1, len(view)))(
            *(value[0] for value in struct.iter_unpack(view.format, view.tobytes()))
        )
        for view in views
    ]
    result = (ctypes.c_double * max(1, len(output)))()
    index = ctypes.c_size_t()
    detail = _Detail()
    function = getattr(library(), symbol)
    pair = [ctypes.POINTER(ctypes.c_double), ctypes.c_size_t]
    function.argtypes = pair * (len(arrays) + 1) + [
        ctypes.POINTER(ctypes.c_size_t),
        ctypes.POINTER(_Detail),
    ]
    function.restype = ctypes.c_int32
    args: list[Any] = []
    for array, view in zip(arrays, views, strict=True):
        args.extend((array, len(view)))
    status = function(*args, result, len(output), ctypes.byref(index), ctypes.byref(detail))
    first = None if index.value == ctypes.c_size_t(-1).value else index.value
    # Shape/pointer failures have no valid results to copy back.
    if status == 0 or first is not None:
        if output.c_contiguous:
            output.cast("B")[:] = b"".join(
                struct.pack(output.format, result[i]) for i in range(len(output))
            )
        else:
            for i in range(len(output)):
                cast("Any", output)[i] = result[i]
    if status:
        error = make_error(status, detail.argument.decode(), detail.reason.decode())
        raise CircuitsBatchError(error.kind, error.name, error.reason, first)
