"""Iterator forms of the `e_series_above` and `e_series_below` functions."""
from __future__ import annotations

from collections.abc import Iterator

from ._functions import e_series_above, e_series_below
from .errors import CircuitsError

STEP = 1e-6  # smaller than the gap between two values of any series


def e_series_above_iter(value: float, series: str) -> Iterator[float]:
    """Yields the series values at or above `value`, rising, one after the other, until the library gives an error.

    Units: same as `e_series_above` (the unit of `value`).

    Example:
        >>> from itertools import islice
        >>> list(islice(e_series_above_iter(value=100.0, series="E12"), 3))
    """
    probe = value
    while True:
        try:
            current = e_series_above(value=probe, series=series)
        except CircuitsError as error:
            if error.kind == "invalid" and error.name == "series":
                raise
            return
        yield current
        probe = current * (1.0 + STEP)


def e_series_below_iter(value: float, series: str) -> Iterator[float]:
    """Yields the series values at or below `value`, falling, one after the other, until the library gives an error.

    Units: same as `e_series_below` (the unit of `value`).

    Example:
        >>> from itertools import islice
        >>> list(islice(e_series_below_iter(value=100.0, series="E12"), 3))
    """
    probe = value
    while True:
        try:
            current = e_series_below(value=probe, series=series)
        except CircuitsError as error:
            if error.kind == "invalid" and error.name == "series":
                raise
            return
        yield current
        probe = current * (1.0 - STEP)
