"""pyrmathcircuits: everyday electronics formulas with tolerances. See README.md."""
from ._functions import *  # noqa: F401,F403
from ._functions import __all__ as _function_names
from .errors import CircuitsError, CircuitsOverflowError
from .iterators import e_series_above_iter, e_series_below_iter

__version__ = "0.1.0"
__all__ = [*_function_names, "CircuitsError", "CircuitsOverflowError", "e_series_above_iter",
           "e_series_below_iter", "__version__"]
