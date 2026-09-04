"""
Gestion des unités — port Python de `SystemeUnites.bas` (module VBA de
SI.xlam) et de `unit.m`, réconciliés (voir docs/RECONCILIATION.md).

Système MKSA interne : toutes les unités de base valent 1.0 (m, kg, s, A,
K, mol, cd, rad, sr). `unit(nom)` renvoie le facteur de conversion vers
cette unité de base.

    >>> from si import unit
    >>> 80 * unit("l/min")            # 80 L/min en m3/s
    0.0013333333333333333
    >>> 80 * unit("l/min") / unit("m3/h")   # 80 L/min en m3/h
    4.8

Limites héritées de l'original (voir SystemeUnites.bas) :
    - puissance entière entre 2 et 6 (suffixe collé à l'unité, ex. "m2", "s3")
    - pas de détection d'erreur dimensionnelle : convertir des Bq/m3 en
      hp/in ne lève aucune erreur
    - symboles produit : "." ou "*" ; symbole quotient : "/"
    - température : passer par CtoK/CtoF/FtoC/FtoK/KtoC/KtoF (si.temperature),
      pas par unit() — une échelle de température a un décalage d'origine,
      pas seulement un facteur multiplicatif
"""

from __future__ import annotations
import re

_PI = 3.14159265358979
_C = 299792458.0        # vitesse de la lumière, m/s
_E = 1.602176487e-19    # charge élémentaire, C (CODATA ~2006, cohérent avec constantes.bas)

# unités de base MKSA : toutes = 1 en interne
_METRE = _KILOGRAM = _SECOND = _AMPERE = _KELVIN = _MOLE = _CANDELA = _RADIAN = _STERADIAN = 1.0

_PREFIXES = {
    "Y": 1e24, "Z": 1e21, "E": 1e18, "P": 1e15, "T": 1e12,
    "G": 1e9, "M": 1e6, "k": 1e3, "h": 1e2,
    "d": 1e-1, "c": 1e-2, "m": 1e-3,
    "u": 1e-6, "\u00b5": 1e-6,  # micro : 'u' ASCII et 'µ' (U+00B5)
    "n": 1e-9, "p": 1e-12, "f": 1e-15, "a": 1e-18, "z": 1e-21, "y": 1e-24,
}

_SEPARATORS = re.compile(r"([./*])")
_POWER_SUFFIX = re.compile(r"^(.*[^0-9])([2-6])$")


def _base_units(name: str) -> float:
    """
    Table des unités reconnues sans préfixe (portage de la fonction privée
    VBA `units` / Matlab `units`). Renvoie 0.0 si `name` n'est pas une
    unité de base connue (sentinelle interne, cf. `prefix`/`unit`).

    IMPORTANT : les valeurs de la table sont des lambdas (évaluation
    paresseuse). Un dict littéral "normal" évaluerait TOUTES ses valeurs à
    chaque appel — y compris tous les `u(...)` récursifs pour des unités
    qui ne sont même pas celles cherchées — contrairement à un
    Select Case/switch qui ne regarde que la branche retenue : ça
    provoquait une récursion infinie lors des premiers tests.

    Corrections apportées par rapport aux sources d'origine (détail dans
    docs/RECONCILIATION.md §3.2-3.3) :
      - "J" dimensionnellement correct (kg.m2/s2, pas kg.m2/s)
      - "°" fonctionne (alias de "deg" — bogué dans le VBA original)
      - "in", "t" réactivées (désactivées par erreur dans une des sources)
      - "dr" corrigé (27+11/32 grains, pas 27*11/32)
      - "st", "pdl", "lbf", "BTU" repris (présents côté Matlab, absents en VBA)
    """
    u = unit  # alias local pour les définitions récursives ci-dessous

    table = {
        # Sans unité
        "1": lambda: 1.0, "#": lambda: 1.0, "%": lambda: 0.01,
        "\u2030": lambda: 0.001,  # pour mille

        # Longueur [L]
        "m": lambda: _METRE,
        "\u00c5": lambda: 1e-10 * u("m"),                 # angström
        "UA": lambda: 149597870700.0 * u("m"),
        "pc": lambda: 648000.0 / _PI * u("UA"),
        "al": lambda: _C * u("yr") * u("m"),
        "NM": lambda: 1852.0 * u("m"),

        # Surface [L^2]
        "b": lambda: 1e-28 * u("m2"),

        # Volume [L^3]
        "L": lambda: u("m3") / 1000.0,
        "l": lambda: u("m3") / 1000.0,

        # Angle
        "rad": lambda: _RADIAN,
        "sr": lambda: _STERADIAN,
        "deg": lambda: (_PI / 180.0) * u("rad"),
        "\u00b0": lambda: (_PI / 180.0) * u("rad"),  # "°" — alias deg (bogué en VBA d'origine)

        # Temps [T]
        "s": lambda: _SECOND,
        "yr": lambda: 31556926.0 * u("s"),
        "mn": lambda: 60.0 * u("s"),
        "min": lambda: 60.0 * u("s"),
        "h": lambda: 3600.0 * u("s"),
        "j": lambda: 24.0 * u("h"),
        "a": lambda: 1.0 * u("yr"),
        "mt": lambda: 1.0 / 12.0 * u("yr"),                # mois

        # Vitesse
        "c": lambda: _C * u("m/s"),

        # Fréquence [T^-1]
        "Hz": lambda: u("1/s"),
        "cps": lambda: u("1/s"),
        "cpm": lambda: u("1/min"),

        # Énergie [E]
        "J": lambda: u("kg.m2/s2"),
        "cal": lambda: 4.184 * u("J"),
        "eV": lambda: _E * u("J"),
        "E_h": lambda: 4.35974434e-18 * u("J"),            # énergie de Hartree

        # Charge électrique [Q]
        "e": lambda: _E,
        "C": lambda: u("A.s"),

        # Courant électrique
        "A": lambda: _AMPERE,

        # Potentiel électrique
        "V": lambda: u("J/C"),

        # Résistance électrique
        "O": lambda: u("ohm"),                             # Ω -> "O" (conflit de caractère)
        "ohm": lambda: u("V/A"),

        # Conductance
        "S": lambda: u("A/V"),

        # Capacitance
        "F": lambda: u("C/V"),

        # Flux magnétique
        "Wb": lambda: u("V.s"),

        # Champ magnétique
        "T": lambda: u("V.s/m2"),
        "G": lambda: 100.0 * u("T") * 1e-6,                # gauss

        # Masse [E][T^2][L^-2]
        "g": lambda: _KILOGRAM * 0.001,
        "t": lambda: u("g") * 1e6,                          # tonne = 1000 kg

        # Puissance
        "W": lambda: u("J/s"),

        # Force
        "N": lambda: u("J/m"),
        "dyn": lambda: 0.0001 * u("N"),

        # Pression
        "Pa": lambda: u("N/m2"),
        "bar": lambda: u("Pa") * 100000.0,
        "atm": lambda: u("Pa") * 101325.0,
        "Torr": lambda: u("Pa") * 133.322368,
        "mmHg": lambda: u("Torr"),
        "mmH2O": lambda: 0.00009678409677 * u("atm"),
        "psi": lambda: 6894.76 * u("Pa"),

        # Inductance
        "H": lambda: u("Wb/A"),

        # Température (échelle absolue seulement — voir docstring)
        "K": lambda: _KELVIN,

        # Quantité de matière
        "mol": lambda: _MOLE,

        # Activité
        "Bq": lambda: 1.0 / u("s"),
        "Ci": lambda: 3.7e10 * u("Bq"),

        # Dose absorbée
        "Gy": lambda: u("J/kg"),
        "Sv": lambda: u("Gy"),
        "rem": lambda: 1.0 / 100.0 * u("Sv"),

        # Intensité lumineuse
        "cd": lambda: _CANDELA,

        # Flux lumineux
        "lm": lambda: u("cd.sr"),

        # Éclairement lumineux
        "lx": lambda: u("lm/m2"),

        # Divers
        "ppm": lambda: 1e-6,

        # Système impérial (UK)
        "cfm": lambda: 28.3168 * u("l/min"),
        "in": lambda: 0.0254 * u("m"),
        "ft": lambda: 12.0 * u("in"),
        "yd": lambda: 3.0 * u("ft"),
        "fur": lambda: 220.0 * u("yd"),
        "mi": lambda: 1760.0 * u("yd"),
        "cu in": lambda: u("in3"),
        "cu ft": lambda: u("ft3"),
        "cu yd": lambda: u("yd3"),
        "fl oz": lambda: 28.413 * u("ml"),
        "pt": lambda: 20.0 * u("fl oz"),
        "qt": lambda: 2.0 * u("pt"),
        "gal": lambda: 8.0 * u("pt"),
        "gr": lambda: 64.8 * u("mg"),
        "dr": lambda: (27.0 + 11.0 / 32.0) * u("gr"),
        "oz": lambda: 28.349523125 * u("g"),
        "lb": lambda: 16.0 * u("oz"),
        "st": lambda: 14.0 * u("lb"),
        "pdl": lambda: 0.1383 * u("N"),
        "lbf": lambda: 4.448 * u("N"),
        "hp": lambda: 745.7 * u("W"),
        "BTU": lambda: 1055.0 * u("J"),
    }
    fn = table.get(name)
    return fn() if fn is not None else 0.0


def prefix(unit_name: str) -> float:
    """
    Résout un nom d'unité éventuellement préfixé (ex. "km", "µs", "daN").
    Reprend fidèlement `prefix`/`Prefix` (VBA et Matlab) : tente d'abord
    l'unité telle quelle, puis un préfixe d'une lettre, puis "da" (déca).
    """
    direct = _base_units(unit_name)
    if direct > 0:
        return direct

    if len(unit_name) > 1 and _base_units(unit_name[1:]) > 0:
        mult = _PREFIXES.get(unit_name[0], 0.0)
        return mult * _base_units(unit_name[1:])

    if len(unit_name) > 2 and unit_name[:2] == "da" and _base_units(unit_name[2:]) > 0:
        return 10.0 * _base_units(unit_name[2:])

    return 0.0


_cache: dict[str, float] = {}


def unit(unit_string: str) -> float:
    """
    Facteur de conversion de `unit_string` vers l'unité de base MKSA.
    Lève `ValueError` si `unit_string` n'est pas reconnue (comme
    `Error()`/`error()` dans les sources VBA/Matlab d'origine).
    """
    if unit_string in _cache:
        return _cache[unit_string]

    tokens = _SEPARATORS.split(unit_string)
    names = tokens[0::2]
    matches = tokens[1::2]

    def resolve(name: str) -> float:
        m = _POWER_SUFFIX.match(name)
        if m:
            base, power = m.group(1), int(m.group(2))
            return prefix(base) ** power
        return prefix(name)

    value = resolve(names[0])
    for name, op in zip(names[1:], matches):
        v = resolve(name)
        value = value / v if op == "/" else value * v

    if value <= 0:
        raise ValueError(
            f"Unit in [{unit_string}] not known. Correct or add unit to units.py."
        )

    _cache[unit_string] = value
    return value


def siread(text: str, new_unit: str = "1") -> float:
    """
    Analyse une chaîne "valeur unité" (ex. "80 l/min") et convertit vers
    `new_unit`. Port de la fonction VBA `siread` (le nombre doit être un
    unique nombre en tête de chaîne, séparé de l'unité par un espace).

        >>> siread("80 l/min", "m3/h")
        4.8
    """
    parts = text.strip().split(" ")
    num = float(parts[0].replace(",", "."))
    unit_token = parts[-1]
    return num * unit(unit_token) / unit(new_unit)
