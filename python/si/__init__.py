"""
si — Système International d'unités : conversion d'unités, constantes
physiques avec incertitude, arrondi métrologique, conversions de
température. Port Python de SI.xlam / unit.m / phyc.m / cons.m /
res_round.m (G. Dougniaux), réconciliés dans docs/RECONCILIATION.md.

    >>> import si
    >>> 80 * si.unit("l/min") / si.unit("m3/h")
    4.8
    >>> si.res_round(3.14159, 0.0026, facon=2)
    '3.1416 \u00b1 0.0026'
    >>> si.CtoF(20)
    68.0
"""

from .value import (
    Value,
    exp, log, log10, log2, sqrt, cbrt, power,
    sin, cos, tan, asin, acos, atan, atan2,
    sinh, cosh, tanh, asinh, acosh, atanh,
    erf, erfc, vsum, mean, vmax, vmin,
)
from .units import unit, prefix, siread
from .constants import constant, constant_pair
from .rounding import nb_chif, res_round, significande, exposant, prefixe, best_unit
from .temperature import CtoK, CtoF, FtoC, FtoK, KtoC, KtoF

__version__ = "1.0.0"

__all__ = [
    "Value",
    "exp", "log", "log10", "log2", "sqrt", "cbrt", "power",
    "sin", "cos", "tan", "asin", "acos", "atan", "atan2",
    "sinh", "cosh", "tanh", "asinh", "acosh", "atanh",
    "erf", "erfc", "vsum", "mean", "vmax", "vmin",
    "unit", "prefix", "siread",
    "constant", "constant_pair",
    "nb_chif", "res_round", "significande", "exposant", "prefixe", "best_unit",
    "CtoK", "CtoF", "FtoC", "FtoK", "KtoC", "KtoF",
]
