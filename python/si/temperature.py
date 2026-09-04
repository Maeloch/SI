"""
Conversions de température — port des 6 fonctions VBA de `SystemeUnites.bas`
(`CtoK`, `CtoF`, `FtoC`, `FtoK`, `KtoC`, `KtoF`). Seules 5 des 6 existaient
côté Matlab isolé (`KtoF.m` manquant) ; les 6 sont ici, par cohérence avec
le VBA réellement déployé (voir docs/RECONCILIATION.md §3.6).

Volontairement en dehors de `unit()` : une échelle de température a un
décalage d'origine, pas seulement un facteur d'échelle, donc n'est pas
représentable par le mécanisme purement multiplicatif de `unit()` — c'est
également la limitation documentée dans la source d'origine.

Écart assumé par rapport au VBA : `CtoK`/`FtoK` du classeur Excel
plafonnent *silencieusement* un résultat négatif à 0 K
(`Application.Max(...,0)`) ; ce port avertit *sans* plafonner (comme les
`.m` isolés), pour ne jamais masquer une valeur d'entrée aberrante.
"""

from __future__ import annotations
import warnings


def CtoK(celsius: float) -> float:
    kelvin = celsius + 273.15
    if kelvin < 0:
        warnings.warn("Absolute temperature cannot be negative!")
    return kelvin


def CtoF(celsius: float) -> float:
    return 9.0 / 5.0 * celsius + 32.0


def FtoC(fahrenheit: float) -> float:
    return (fahrenheit - 32.0) * 5.0 / 9.0


def FtoK(fahrenheit: float) -> float:
    return CtoK(FtoC(fahrenheit))


def KtoC(kelvin: float) -> float:
    if kelvin < 0:
        warnings.warn("Absolute temperature cannot be negative!")
    return kelvin - 273.15


def KtoF(kelvin: float) -> float:
    return CtoF(KtoC(kelvin))
