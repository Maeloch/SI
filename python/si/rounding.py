"""
Arrondi métrologique (note technique LNHB/04-13, Bé/Blanchis/Dulieu) et
notation scientifique/ingénieur — port Python de `ChiffreSignificatif.bas`
(VBA, source de vérité car réellement déployée) plutôt que de `res_round.m`,
dont le comportement diverge sur deux points (voir docs/RECONCILIATION.md
§3.1) :

  - `nb_chif` peut être négatif (arrondi à la dizaine/centaine pour une
    grosse incertitude) — pas de plancher à 1.
  - l'incertitude est arrondie **par excès** (`RoundUp`), jamais au plus
    proche : pratique métrologique usuelle (ne jamais sous-estimer
    l'incertitude affichée).

Ces deux comportements sont ceux de la macro VBA réellement utilisée en
routine ; ils diffèrent des deux `res_round.m` reçus (voir
docs/RECONCILIATION.md).
"""

from __future__ import annotations
import math
from decimal import Decimal, ROUND_HALF_UP, ROUND_UP


def nb_chif(incertitude: float) -> int:
    """Nombre de décimales à conserver (peut être négatif) — LNHB/04-13, règle x=5."""
    return -1 - math.floor(math.log10(incertitude / 50))


def _dround(x: float, n: int, mode) -> float:
    """Arrondit x à 10^-n près selon `mode` (ROUND_HALF_UP ou ROUND_UP),
    comme Application.Round / Application.RoundUp d'Excel (n peut être < 0).
    Passe par Decimal(str(x)) pour éviter les artefacts de la base binaire."""
    if x == 0:
        return 0.0
    quant = Decimal(1).scaleb(-n)
    return float(Decimal(str(x)).quantize(quant, rounding=mode))


def _round(x: float, n: int) -> float:
    return _dround(x, n, ROUND_HALF_UP)  # "moitié" s'éloigne de zéro, comme Excel ROUND


def _round_up(x: float, n: int) -> float:
    return _dround(x, n, ROUND_UP)       # toujours vers l'extérieur, comme Excel ROUNDUP


def _fixed(x: float, n: int) -> str:
    """Reproduit Application.Fixed(x, n) — n décimales affichées (0 si n<0),
    séparateur de milliers virgule (style anglo-saxon ; voir `locale=`)."""
    ndisp = max(n, 0)
    return f"{x:,.{ndisp}f}"


def _to_french(s: str) -> str:
    """Reproduit `toFrench` (VBA) : "," -> " " (milliers) puis "." -> ","
    (décimale) — utile pour un rendu à la française dans une cellule Excel."""
    return s.replace(",", " ").replace(".", ",")


def res_round(
    resultat: float,
    incertitude: float,
    facon: int = 2,
    elargissement: float = 1,
    ecrire_k: bool = False,
    unite: str = "",
    locale: str = "en",
):
    """
    Arrondit `resultat` et son incertitude-type `incertitude` au nombre de
    chiffres significatifs adapté (LNHB/04-13), avec un facteur
    d'élargissement optionnel `elargissement` (k).

    `facon` : 0 -> tuple `(valeur_formatee, incertitude_formatee)` ;
              1 -> `"V (u)"` (u = derniers chiffres de l'incertitude) ;
              2 -> `"V ± U"` (défaut) ; -1 -> `"V"` seule ; -2 -> `"U"` seule.
    `locale`: "en" (point décimal, milliers ',' — défaut Python/Excel brut)
              ou "fr" (virgule décimale, milliers ' ' — comme les classeurs
              Excel français de la source, via `toFrench`).

    NB : le VBA d'origine ajoute inconditionnellement un espace de tête à
    `unite` dès que ce paramètre est fourni (y compris vide par défaut) ;
    empiriquement (valeurs mises en cache de SI_aide.xlsx, ex.
    `res_round(12000,100,2)` -> `"12 000 ± 100"`, sans espace final), ce
    n'est *pas* ce qu'exécute réellement Excel pour le cas par défaut. Ce
    port suit donc le comportement observé : pas de suffixe quand `unite`
    est vide.
    """
    if facon not in (0, 1, 2, -1, -2):
        raise ValueError("facon must be one of {0, 1, 2, -1, -2}")

    n = nb_chif(incertitude)
    v = _round(resultat, n)
    u = _round_up(elargissement * incertitude, n)

    def fixed(x, ndec=None):
        return _fixed(x, n if ndec is None else ndec)

    if facon == 0:
        s0, s1 = fixed(v), fixed(u)
        return (_to_french(s0), _to_french(s1)) if locale == "fr" else (s0, s1)

    suffix_k = f" (k={elargissement:g})" if ecrire_k else ""
    suffix_u = f" {unite}" if unite else ""

    if facon == 1:
        raw = f"{fixed(v)} ({fixed(u * 10 ** n, 0)})" + suffix_k + suffix_u
    elif facon == 2:
        raw = f"{fixed(v)} \u00b1 {fixed(u)}" + suffix_k + suffix_u
    elif facon == -1:
        raw = fixed(v) + suffix_u
    else:  # -2
        raw = fixed(u) + suffix_u

    return _to_french(raw) if locale == "fr" else raw


_PREFIX_BY_EXP = {
    24: "Y", 21: "Z", 18: "E", 15: "P", 12: "T", 9: "G", 6: "M", 3: "k", 2: "h", 1: "da",
    -1: "d", -2: "c", -3: "m", -6: "\u00b5", -9: "n", -12: "p", -15: "f", -18: "a", -21: "z", -24: "y",
}


def prefixe(puissance: int) -> str:
    """Préfixe SI associé à l'exposant `puissance` (ex. 3 -> "k"). Chaîne
    vide si `puissance` n'est pas un exposant "préfixable" (ni multiple de
    3, ni dans [-2, 2]) — comportement d'origine, non un bug."""
    return _PREFIX_BY_EXP.get(int(round(puissance)), "")


def significande(valeur: float, incertitude: float = 0.0, multiple_de_trois: bool = False):
    """
    Renvoie `(mantisse, incertitude_mise_a_echelle, exposant)` tel que
    `valeur == mantisse * 10**exposant`. Avec `multiple_de_trois=True`,
    l'exposant est toujours un multiple de 3 (notation ingénieur), sinon la
    mantisse est ramenée entre 1 et 10.

    Contrairement au VBA d'origine (qui boucle indéfiniment pour une
    `valeur` négative — les deux `While` ne terminent jamais), ce port
    opère sur `abs(valeur)` et restaure le signe : amélioration
    volontaire, documentée dans docs/RECONCILIATION.md, pas un simple
    portage littéral.
    """
    if valeur == 0:
        return 0.0, 0.0, 0

    sign = -1.0 if valeur < 0 else 1.0
    r0 = abs(valeur)
    r2 = 0
    step, low, high = (1000.0, 1000, 1) if multiple_de_trois else (10.0, 10, 1)
    exp_step = 3 if multiple_de_trois else 1

    while r0 >= low:
        r0 /= step
        r2 += exp_step
    while r0 <= high:
        r0 *= step
        r2 -= exp_step

    r1 = incertitude * (10.0 ** (-r2))
    return sign * r0, r1, r2


def exposant(valeur: float, multiple_de_trois: bool = False) -> int:
    """Exposant renvoyé par `significande` (raccourci)."""
    return significande(valeur, 0.0, multiple_de_trois)[2]


def best_unit(
    valeur: float,
    incertitude: float,
    unite: str,
    facon: int = 2,
    elargissement: float = 1,
    ecrire_k: bool = True,
) -> str:
    """
    Choisit automatiquement le préfixe le plus lisible pour exprimer
    `valeur ± incertitude` dans `unite`, et renvoie la chaîne formatée
    (ex. `best_unit(12000, 100, "g/cm3")` -> `"12.00 \u00b1 0.20 kg/cm3"`).

    Port fidèle de la fonction VBA `bestUnit` — import tardif de `si.units`
    pour éviter un cycle (units -> rounding n'est pas utilisé, mais
    rounding -> units l'est ici).

    Portage mécanique : contrairement à res_round/significande/exposant/
    prefixe (validés contre des valeurs mises en cache de SI_aide.xlsx),
    `bestUnit` n'a **pas** d'exemple documenté dans ce classeur — sa
    logique de re-étiquetage autour du kilogramme (seule unité de base SI
    à porter elle-même un préfixe) est reprise telle quelle mais n'a pas pu
    être recoupée empiriquement.
    """
    from .units import unit  # import tardif : évite un cycle au chargement du paquet

    if incertitude <= 0:
        incertitude = valeur * 0.05
    if unite == "":
        unite = "#"

    from .units import prefix as _prefix_factor

    m, u_scaled, exp10 = significande(valeur * unit(unite), incertitude * unit(unite), True)

    t2 = _prefix_factor(unite)
    if t2 == 1:
        u = unite
    elif t2 == 10:
        u = unite[-max(len(unite) - 2, 1):]
    else:
        u = unite[-max(len(unite) - 1, 1):]

    # cas particulier kg : seule unité de base SI portant déjà un préfixe
    if u.endswith("g"):
        exp10 += 3
    if u == "kg":
        u = "g"

    label = f"{prefixe(exp10)}{u}"
    body = res_round(m, u_scaled, facon, elargissement, False)
    if facon > 0 and ecrire_k:
        return f"{body} {label} (k={elargissement:g})"
    return f"{body} {label}"
