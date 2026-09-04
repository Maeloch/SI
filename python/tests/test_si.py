"""
Tests du paquet `si`, en grande partie recoupés contre les valeurs mises en
cache extraites de SI_aide.xlsx (colonnes de formules déjà évaluées par
Excel) — voir docs/RECONCILIATION.md §4 pour le tableau de référence.
"""
import math
import sys
import os
import warnings

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import si


# ---------------------------------------------------------------------------
# Référence directe SI_aide.xlsx — feuille "Chiffres significatifs"
# ---------------------------------------------------------------------------

def test_significande_reference_values():
    assert si.significande(12000) == (1.2, 0.0, 4)
    assert si.significande(12000, multiple_de_trois=False) == (1.2, 0.0, 4)
    assert si.significande(12000, multiple_de_trois=True) == (12.0, 0.0, 3)
    m, u, e = si.significande(12000, 100)
    assert (round(m, 6), round(u, 6), e) == (1.2, 0.01, 4)
    m, u, e = si.significande(12000, 100, multiple_de_trois=True)
    assert (round(m, 6), round(u, 6), e) == (12.0, 0.1, 3)


def test_exposant_reference_values():
    assert si.exposant(12000) == 4
    assert si.exposant(12000, False) == 4
    assert si.exposant(12000, True) == 3


def test_prefixe_reference_values():
    assert si.prefixe(4) == ""     # 4 n'est ni multiple de 3 ni dans [-2,2]
    assert si.prefixe(3) == "k"


def test_res_round_reference_values():
    # facon=0 -> tuple (equiv. du 1er element affiche par Excel en cellule simple)
    assert si.res_round(12000, 100, facon=0, locale="fr")[0] == "12 000"
    assert si.res_round(12000, 100, facon=1, locale="fr") == "12 000 (10)"
    assert si.res_round(12000, 100, facon=2, locale="fr") == "12 000 \u00b1 100"
    assert si.res_round(12000, 100, facon=1, elargissement=2, locale="fr") == "12 000 (20)"
    assert si.res_round(12000, 100, facon=2, elargissement=2, locale="fr") == "12 000 \u00b1 200"
    assert si.res_round(12000, 100, facon=1, elargissement=2, ecrire_k=True, locale="fr") == "12 000 (20) (k=2)"
    assert si.res_round(12000, 100, facon=2, elargissement=2, ecrire_k=True, locale="fr") == "12 000 \u00b1 200 (k=2)"


def test_res_round_worked_example_g_per_cm3():
    # F6 de SI_aide.xlsx : 12000 g/cm3 ± 100, k=2 -> "12,00 ± 0,20 kg/cm3"
    m, u, e = si.significande(12000, 100, True)
    body = si.res_round(m, u, facon=2, elargissement=2, ecrire_k=False, locale="fr")
    result = f"{body} {si.prefixe(e)}g/cm3"
    assert result == "12,00 \u00b1 0,20 kg/cm3"


def test_constants_reference_values():
    ref = {
        "pi": 3.14159265358979, "c": 299792458.0, "h": 6.62606896e-34,
        "hbar": 1.054571628e-34, "e": 1.602176487e-19, "epsilon0": 8.854187817620399e-12,
        "mu0": 1.256637061435916e-06, "alpha": 0.0072973525385386555,
        "kB": 1.3806504e-23, "g": 9.80665, "G": 6.67408e-11, "NA": 6.02214179e+23,
    }
    # Ces 12 valeurs sont celles de constantes.bas (VBA, sans incertitude) ;
    # constant() (Python) porte phyc.m (avec incertitude), pas constantes.bas :
    # seules pi, g sont numériquement identiques entre les deux sources
    # (les autres diffèrent car CODATA/formulation différente — voir
    # docs/RECONCILIATION.md §3.4). On ne verifie ici que ce qui doit
    # coincider par construction.
    # "pi" : constantes.bas (14 chiffres) et phyc.m (20 chiffres saisis)
    # arrondissent au double le plus proche à ~3e-15 pres l'un de l'autre :
    # écart réel entre les deux sources d'origine (pas une régression du
    # portage), documenté ici plutôt que masqué par une égalité stricte.
    assert math.isclose(si.constant("pi").n, ref["pi"], rel_tol=1e-14)
    assert si.constant("g").n == ref["g"]  # même littéral dans les deux sources -> égalité stricte


# ---------------------------------------------------------------------------
# unit() — conversions de base + corrections documentees (RECONCILIATION.md §3.2/3.3)
# ---------------------------------------------------------------------------

def test_unit_basic_conversion():
    # 80 L/min -> m3/h : 80*0.001/60 m3/s * 3600 s/h = 4.8 m3/h
    assert math.isclose(80 * si.unit("l/min") / si.unit("m3/h"), 4.8, rel_tol=1e-9)


def test_unit_siread():
    assert math.isclose(si.siread("80 l/min", "m3/h"), 4.8, rel_tol=1e-9)


def test_unit_degree_alias_fixed():
    # "°" etait bogue en VBA d'origine (variable non retournee) -> corrige ici
    assert math.isclose(si.unit("\u00b0"), si.unit("deg"), rel_tol=1e-12)
    assert math.isclose(si.unit("deg"), math.pi / 180, rel_tol=1e-9)


def test_unit_inch_chain_fixed():
    # 'in' etait desactivee dans un des unit.m -> toute la chaine imperiale
    # de longueur en dependait (cassee a 0 dans cette version-la)
    assert math.isclose(si.unit("in"), 0.0254, rel_tol=1e-9)
    assert math.isclose(si.unit("ft"), 12 * 0.0254, rel_tol=1e-9)
    assert math.isclose(si.unit("mi"), 1760 * 3 * 12 * 0.0254, rel_tol=1e-6)


def test_unit_tonne_enabled():
    # 't' etait commentee en VBA bien que documentee dans SI_aide.xlsx
    assert math.isclose(si.unit("t"), 1000.0, rel_tol=1e-9)  # 1000 kg, kg=1 en interne


def test_unit_dram_ounce_pound_fixed():
    # bug "27*11/32" au lieu de "27+11/32" grains -> oz/lb faux d'un facteur ~2.95
    # dans les deux unit.m (VBA s'en tire car 'oz' y est defini independamment)
    gram = si.unit("g")
    assert math.isclose(si.unit("oz") / gram, 28.349523125, rel_tol=1e-6)
    assert math.isclose(si.unit("lb") / gram, 453.59237, rel_tol=1e-4)
    # dr corrige : 27+11/32 = 27.34375 grains
    assert math.isclose(si.unit("dr") / si.unit("gr"), 27.34375, rel_tol=1e-9)


def test_unit_joule_dimension_fixed():
    # bug documente : "kg.m2/s" (faux, il manque /s) -> "kg.m2/s2" (juste)
    # sans consequence numerique ici (unites de base = 1 en interne), mais
    # la version dimensionnellement correcte doit rester coherente en soi
    assert math.isclose(si.unit("J"), si.unit("kg.m2/s2"), rel_tol=1e-12)
    assert math.isclose(si.unit("W"), si.unit("J/s"), rel_tol=1e-9)


def test_unit_unknown_raises():
    try:
        si.unit("not_a_real_unit")
    except ValueError:
        pass
    else:
        raise AssertionError("unit() should raise ValueError for an unknown unit")


# ---------------------------------------------------------------------------
# Value — arithmetique et propagation d'incertitude
# ---------------------------------------------------------------------------

def test_value_arithmetic():
    a = si.Value(3.0, 0.1)
    b = si.Value(2.0, 0.05)
    p = a * b
    assert p.n == 6.0
    assert math.isclose(p.u, math.hypot(3.0 * 0.05, 2.0 * 0.1), rel_tol=1e-12)

    s = a + b
    assert s.n == 5.0
    assert math.isclose(s.u, math.hypot(0.1, 0.05), rel_tol=1e-12)


def test_value_mixed_scalar():
    a = si.Value(3.0, 0.1)
    r = a * 2
    assert r.n == 6.0 and math.isclose(r.u, 0.2, rel_tol=1e-12)
    r2 = 2 * a
    assert r2.n == r.n and math.isclose(r2.u, r.u, rel_tol=1e-12)


def test_value_sqrt_pow():
    a = si.Value(4.0, 0.2)
    r = si.sqrt(a)
    assert r.n == 2.0
    assert math.isclose(r.u, 0.2 / (2 * 2), rel_tol=1e-9)


# ---------------------------------------------------------------------------
# Temperature
# ---------------------------------------------------------------------------

def test_temperature_roundtrip():
    for t_c in (-40, 0, 20, 100):
        assert math.isclose(si.KtoC(si.CtoK(t_c)), t_c, rel_tol=1e-9, abs_tol=1e-9)
        assert math.isclose(si.FtoC(si.CtoF(t_c)), t_c, rel_tol=1e-9, abs_tol=1e-9)
        assert math.isclose(si.KtoF(si.CtoK(si.FtoC(si.CtoF(t_c)))), si.CtoF(t_c), rel_tol=1e-6, abs_tol=1e-6)

    assert si.CtoF(0) == 32.0
    assert si.CtoF(100) == 212.0
    assert math.isclose(si.CtoK(0), 273.15, rel_tol=1e-9)


def test_temperature_warns_below_absolute_zero():
    with warnings.catch_warnings(record=True) as w:
        warnings.simplefilter("always")
        si.CtoK(-300)  # en dessous du zero absolu (-273.15 degC)
        assert len(w) == 1
        assert "negative" in str(w[0].message)


if __name__ == "__main__":
    import inspect
    ns = dict(globals())
    tests = [f for name, f in ns.items() if name.startswith("test_") and inspect.isfunction(f)]
    failed = 0
    for t in tests:
        try:
            t()
            print(f"OK   {t.__name__}")
        except Exception as e:
            failed += 1
            print(f"FAIL {t.__name__}: {e!r}")
    print(f"\n{len(tests)-failed}/{len(tests)} tests passed")
    sys.exit(1 if failed else 0)
