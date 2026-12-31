"""pyrmathcircuits: everyday electronics formulas with tolerances. See README.md."""
from ._batch import *
from ._batch import __all__ as _batch_names
from ._functions import *
from ._functions import __all__ as _function_names
from .errors import CircuitsBatchError, CircuitsError, CircuitsOverflowError
from .iterators import e_series_above_iter, e_series_below_iter

__version__ = "0.1.0"
__all__ = list(_function_names) + list(_batch_names) + ["CircuitsBatchError"]
__all__ += ["CircuitsError", "CircuitsOverflowError", "__version__", "e_series_above_iter", "e_series_below_iter"]
