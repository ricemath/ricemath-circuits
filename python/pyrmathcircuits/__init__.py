"""pyrmathcircuits: everyday electronics formulas with tolerances. See README.md."""
from . import _batch, _functions
from ._batch import *
from ._functions import *
from .errors import CircuitsBatchError, CircuitsError, CircuitsOverflowError
from .iterators import e_series_above_iter, e_series_below_iter

__version__ = "0.1.0"
__all__ = []
__all__ += _functions.__all__
__all__ += _batch.__all__
__all__ += ["CircuitsBatchError"]
__all__ += ["CircuitsError", "CircuitsOverflowError", "__version__", "e_series_above_iter", "e_series_below_iter"]
