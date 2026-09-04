"""
Constantes physiques avec incertitude-type — port Python de `phyc.m`
(et de son enveloppe `cons.m`). Valeurs CODATA (vintage ~2010-2012, celui
de la source d'origine — non re-daté ici, cf. docs/RECONCILIATION.md).

    >>> from si import constant
    >>> me = constant("me")
    >>> me.n, me.u
    (9.10938291e-31, 4e-40)

`constant()` équivaut à `phyc.m` (renvoie un `Value`) ; `constant_pair()`
équivaut à `cons.m` (renvoie le couple `(valeur, incertitude)`).
"""

from __future__ import annotations
from .value import Value
from .units import unit

_cache: dict[str, Value] = {}


def constant(symbol: str) -> Value:
    """Constante physique `symbol`, comme `Value(nominal, incertitude-type)`."""
    if symbol in _cache:
        return _cache[symbol]

    c = constant  # alias pour les définitions récursives ci-dessous

    if symbol == "pi":
        v = Value(3.14159265358979323846) * unit("1")
    elif symbol == "c":
        v = Value(2.99792458e8) * unit("m/s")
    elif symbol == "h":
        v = Value(4.135667516e-15, 0.000000091e-15) * unit("eV/s")
    elif symbol == "hbar":
        v = c("h") / (2 * c("pi"))
    elif symbol == "G":
        v = Value(6.67384e-11, 0.00080e-11) * unit("m3/kg/s2")

    # Unités naturelles de Planck
    elif symbol == "P_L":
        v = (c("hbar") * c("G") / c("c") ** 3) ** 0.5
    elif symbol == "P_M":
        v = (c("hbar") * c("c") / c("G")) ** 0.5
    elif symbol == "P_T":
        v = (c("hbar") * c("G") / c("c") ** 5) ** 0.5
    elif symbol == "P_Q":
        v = (4 * c("pi") * c("epsilon0") * c("hbar") * c("c")) ** 0.5
    elif symbol == "P_K":
        v = (c("hbar") * c("c") ** 5 / (c("G") * c("kB") ** 2)) ** 0.5

    # Électromagnétisme
    elif symbol == "mu0":
        v = 4 * c("pi") * 1e-7 * unit("V.s/A2/s2")
    elif symbol == "epsilon0":
        v = 1 / (c("c") ** 2 * c("mu0"))
    elif symbol == "Z0":
        v = c("c") * c("mu0")
    elif symbol == "ke":
        v = 1 / (4 * c("pi") * c("epsilon0"))
    elif symbol == "e":
        v = Value(1.602176565e-19, 0.000000035e-19) * unit("C")
    elif symbol == "muB":
        v = c("e") * c("hbar") / (2 * c("me"))
    elif symbol == "G0":
        v = 2 * c("e") ** 2 / c("h")
    elif symbol == "KJ":
        v = 2 * c("e") / c("h")
    elif symbol == "phi0":
        v = 1 / c("KJ")
    elif symbol == "muN":
        v = c("KJ") * c("h") ** 2 / (8 * c("pi") * c("mp"))
    elif symbol == "R_K":
        v = c("h") / c("e") ** 2

    # Atomique et nucléaire
    elif symbol == "a0":
        v = c("alpha") / (4 * c("pi") * c("Ry"))
    elif symbol == "re":
        v = c("e") ** 2 / (4 * c("pi") * c("epsilon0") * c("me") * c("c") ** 2)
    elif symbol == "me":
        v = Value(9.10938291e-31, 0.00000040e-31) * unit("kg")
    elif symbol == "GF":
        v = Value(1.166364e-5, 0.000005e-5) * unit("1/GeV2") * (c("hbar") * c("c")) ** 3
    elif symbol == "alpha":
        v = c("e") ** 2 / (4 * c("pi") * c("epsilon0") * c("hbar") * c("c"))
    elif symbol == "E_h":
        v = 2 * c("Ry") * c("h") * c("c")
    elif symbol == "mp":
        v = Value(1.672621777e-27, 0.000000074e-27) * unit("kg")
    elif symbol == "qc":
        v = c("h") / (2 * c("me"))
    elif symbol == "Ry":
        v = c("alpha") ** 2 * c("me") * c("c") / (2 * c("h"))
    elif symbol == "Tc":
        v = (8 * c("pi") / 3) * c("re") ** 2

    # Physico-chimie
    elif symbol == "amu":
        v = Value(931.494061, 0.000021) * unit("MeV")
    elif symbol == "amc":
        v = Value(1.660538921e-27, 0.000000073e-27) * unit("kg")
    elif symbol == "NA":
        v = Value(6.02214129e23, 0.00000027e23) * unit("1/mol")
    elif symbol == "kB":
        v = c("R") / c("NA")
    elif symbol == "F":
        v = c("NA") * c("e")
    elif symbol == "R":
        v = Value(8.3144621, 0.0000075) * unit("J/K/mol")
    elif symbol == "sigma":
        v = c("pi") ** 2 * c("kB") ** 4 / (60 * c("hbar") ** 3 * c("c") ** 2)
    elif symbol == "b":
        v = Value(2.8977721e-3, 0.0000026e-3) * unit("m.K")

    # Constantes manquantes du CODATA (reprises telles quelles de phyc.m)
    elif symbol == "g":
        v = Value(9.80665) * unit("m/s2")
    elif symbol == "atm":
        v = Value(101325) * unit("Pa")
    elif symbol == "Mu":
        v = Value(1) * unit("kg/mol")

    else:
        raise ValueError(f"Symbol [{symbol}] not known. Correct or add it to constants.py.")

    _cache[symbol] = v
    return v


def constant_pair(symbol: str) -> tuple[float, float]:
    """Équivalent de `cons.m` : renvoie `(valeur, incertitude)` en flottants nus."""
    v = constant(symbol)
    return v.n, v.u
