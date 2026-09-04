"""
Value — nombre avec incertitude-type associée (n ± u), et propagation
d'incertitude par la méthode standard (dérivées partielles en quadrature,
hypothèse de grandeurs indépendantes).

Port de `value.m` (Matlab/Octave, classdef complet) — l'ancien `value.h`
C++ (2013) partageait la même API mais restait un prototype ; cette classe
Python en reprend fidèlement les formules de propagation.

Usage :
    >>> from si import Value
    >>> a = Value(3.0, 0.1)
    >>> b = Value(2.0, 0.05)
    >>> a * b
    Value(n=6.0, u=0.20615528128088303)
"""

from __future__ import annotations
import math
from numbers import Real


def _as_value(x: "Value | Real") -> "Value":
    """Convertit un scalaire nu en Value(n, 0) ; laisse un Value inchangé."""
    if isinstance(x, Value):
        return x
    return Value(float(x), 0.0)


class Value:
    __slots__ = ("n", "u")

    def __init__(self, n: float = 0.0, u: float = 0.0):
        self.n = float(n)
        self.u = float(u)

    # -- représentation ---------------------------------------------------
    def __repr__(self) -> str:
        return f"Value(n={self.n!r}, u={self.u!r})"

    def __str__(self) -> str:
        return f"{self.n:g} \u00b1 {self.u:g}"

    def __iter__(self):
        # permet `n, u = my_value` comme les tuples (val,unc) de cons.m
        return iter((self.n, self.u))

    # -- arithmétique -------------------------------------------------------
    def __add__(self, other):
        o = _as_value(other)
        return Value(self.n + o.n, math.hypot(self.u, o.u))

    __radd__ = __add__

    def __sub__(self, other):
        o = _as_value(other)
        return Value(self.n - o.n, math.hypot(self.u, o.u))

    def __rsub__(self, other):
        return _as_value(other).__sub__(self)

    def __mul__(self, other):
        o = _as_value(other)
        return Value(self.n * o.n, math.hypot(self.n * o.u, o.n * self.u))

    __rmul__ = __mul__

    def __truediv__(self, other):
        o = _as_value(other)
        return Value(
            self.n / o.n,
            math.hypot(self.u / o.n, self.n * o.u / (o.n ** 2)),
        )

    def __rtruediv__(self, other):
        return _as_value(other).__truediv__(self)

    def __neg__(self):
        return Value(-self.n, self.u)

    def __pos__(self):
        return Value(+self.n, self.u)

    def __abs__(self):
        return Value(abs(self.n), self.u)

    def __pow__(self, p):
        p = float(p)
        return Value(self.n ** p, abs(self.u * p * self.n ** (p - 1)))

    # -- comparaisons (sur la valeur nominale, comme value.m) --------------
    def __lt__(self, other):
        return self.n < _as_value(other).n

    def __le__(self, other):
        return self.n <= _as_value(other).n

    def __gt__(self, other):
        return self.n > _as_value(other).n

    def __ge__(self, other):
        return self.n >= _as_value(other).n

    def __eq__(self, other):
        return self.n == _as_value(other).n

    def __ne__(self, other):
        return self.n != _as_value(other).n

    def __hash__(self):
        return hash((self.n, self.u))

    # -- incertitude relative ------------------------------------------------
    def urel(self) -> float:
        """Incertitude relative |u/n|, telle que définie dans value.m."""
        return abs(self.u / self.n) if self.n != 0 else float("inf")


# -- fonctions mathématiques libres (miroir de value.m / value.h) -----------
# Chacune reprend la dérivée analytique utilisée dans value.m pour propager
# l'incertitude ; formules identiques à celles de value.h (C++) et value.m.

def exp(v: Value) -> Value:
    e = math.exp(v.n)
    return Value(e, abs(e * v.u))


def log(v: Value) -> Value:
    return Value(math.log(v.n), abs(v.u / v.n))


def log10(v: Value) -> Value:
    return Value(math.log10(v.n), abs(v.u / (v.n * math.log(10))))


def log2(v: Value) -> Value:
    return Value(math.log2(v.n), abs(v.u / (v.n * math.log(2))))


def sqrt(v: Value) -> Value:
    r = math.sqrt(v.n)
    return Value(r, abs(v.u / (2 * r)))


def cbrt(v: Value) -> Value:
    return v ** (1.0 / 3.0)


def power(v: Value, p) -> Value:
    return v ** p


def sin(v: Value) -> Value:
    return Value(math.sin(v.n), abs(v.u * math.cos(v.n)))


def cos(v: Value) -> Value:
    return Value(math.cos(v.n), abs(v.u * math.sin(v.n)))


def tan(v: Value) -> Value:
    return Value(math.tan(v.n), abs(v.u / math.cos(v.n) ** 2))


def asin(v: Value) -> Value:
    return Value(math.asin(v.n), abs(v.u / math.sqrt(1 - v.n ** 2)))


def acos(v: Value) -> Value:
    return Value(math.acos(v.n), abs(v.u / math.sqrt(1 - v.n ** 2)))


def atan(v: Value) -> Value:
    return Value(math.atan(v.n), abs(v.u / (1 + v.n ** 2)))


def atan2(y: Value, x: Value) -> Value:
    y, x = _as_value(y), _as_value(x)
    d = x.n ** 2 + y.n ** 2
    return Value(
        math.atan2(y.n, x.n),
        math.hypot(x.n / d * y.u, y.n / d * x.u),
    )


def sinh(v: Value) -> Value:
    return Value(math.sinh(v.n), abs(v.u * math.cosh(v.n)))


def cosh(v: Value) -> Value:
    return Value(math.cosh(v.n), abs(v.u * math.sinh(v.n)))


def tanh(v: Value) -> Value:
    return Value(math.tanh(v.n), abs(v.u / math.cosh(v.n) ** 2))


def asinh(v: Value) -> Value:
    return Value(math.asinh(v.n), abs(v.u / math.sqrt(v.n ** 2 + 1)))


def acosh(v: Value) -> Value:
    return Value(math.acosh(v.n), abs(v.u / math.sqrt(v.n ** 2 - 1)))


def atanh(v: Value) -> Value:
    return Value(math.atanh(v.n), abs(v.u / (1 - v.n ** 2)))


def erf(v: Value) -> Value:
    return Value(math.erf(v.n), abs(v.u * 2 / math.sqrt(math.pi) * math.exp(-v.n ** 2)))


def erfc(v: Value) -> Value:
    return Value(math.erfc(v.n), abs(v.u * 2 / math.sqrt(math.pi) * math.exp(-v.n ** 2)))


def vsum(values) -> Value:
    r = Value(0.0, 0.0)
    for v in values:
        r = r + v
    return r


def mean(values) -> Value:
    values = list(values)
    return vsum(values) / len(values)


def vmax(values) -> Value:
    values = list(values)
    return max(values, key=lambda v: v.n)


def vmin(values) -> Value:
    values = list(values)
    return min(values, key=lambda v: v.n)
