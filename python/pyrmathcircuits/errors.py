"""Errors of pyrmathcircuits.

Every error is a `CircuitsError`, which is also a `ValueError`. An error of kind `overflow` is a
`CircuitsOverflowError`, which is also an `OverflowError`. Each error has three fields:
`kind`, `name` (the argument that the library rejected) and `reason`.
"""

KINDS = (None, "invalid", "length", "overflow", "null", "internal")


class CircuitsError(ValueError):
    """The library rejected an input. Fields: `kind`, `name` (the argument) and `reason`."""

    kind: str
    name: str
    reason: str

    def __init__(self, kind: str, name: str, reason: str) -> None:
        super().__init__(f"{kind}: {name}: {reason}" if name else f"{kind}: {reason}")
        self.kind = kind
        self.name = name
        self.reason = reason


class CircuitsOverflowError(CircuitsError, OverflowError):
    """A number does not fit. It is a `CircuitsError` and an `OverflowError`."""


def make_error(status: int, name: str, reason: str) -> CircuitsError:
    """Builds the error for a status of the C interface (or for a check in Python)."""
    kind = KINDS[status] if 0 < status < len(KINDS) else "internal"
    assert kind is not None
    cls = CircuitsOverflowError if kind == "overflow" else CircuitsError
    return cls(kind, name, reason)


class CircuitsBatchError(CircuitsError):
    """A batch error after writing all rows. `index` is the first invalid row, or None."""

    def __init__(self, kind: str, name: str, reason: str, index: int | None) -> None:
        super().__init__(kind, name, reason)
        self.index = index
