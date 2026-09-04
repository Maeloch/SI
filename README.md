# SI — Système International d'unités

Boîte à outils pour le Système international d'unités : conversion
d'unités, constantes physiques avec incertitude, arrondi métrologique
(note technique LNHB/04-13) et conversions de température — en **Python,
C, Matlab/Octave et VBA (Excel)**.

Auteur d'origine : G. Dougniaux (module VBA `SystemeUnites`, v1 : 2016,
v2 : 2019). Ce dépôt réunit et réconcilie plusieurs versions reçues du
même projet (voir [`docs/RECONCILIATION.md`](docs/RECONCILIATION.md) pour
le détail complet : sources, écarts trouvés entre elles, et décisions
prises) ; **tous les chiffres présentés ci-dessous sont testés et validés**
contre les valeurs réellement calculées par Excel (`SI_aide.xlsx`).

## Licence

GNU GPL v3 — voir [`LICENSE`](LICENSE).

## Contenu du dépôt

| Dossier | Langage | Convention d'usage | Statut |
|---|---|---|---|
| [`python/`](python/) | Python ≥ 3.9 | `import si` | Réécrit, 19/19 tests |
| [`c/`](c/) | C99 | `#include "si.h"` | Réécrit, 37/37 tests |
| [`matlab/`](matlab/) | Matlab / Octave | `addpath('matlab')` | Réconcilié, 31/31 tests |
| [`vba/`](vba/) | VBA (Excel) | complément `SI.xlam` | Tel quel (voir `vba/README.md`) |
| [`docs/`](docs/) | — | — | `RECONCILIATION.md` : sources, écarts, décisions |

## Principe de la bibliothèque

Système MKSA interne : les unités de base (m, kg, s, A, K, mol, cd, rad,
sr) valent toutes **1.0**. `unit()` (Python/C/Matlab) ou `unit`/`siread`
(VBA) renvoient un facteur de conversion vers cette base.

```python
import si
80 * si.unit("l/min") / si.unit("m3/h")   # 80 L/min en m3/h -> 4.8
si.res_round(3.14159, 0.0026, facon=2)     # -> '3.142 ± 0.003'
me = si.constant("me")                     # masse de l'électron, avec incertitude
si.CtoF(20)                                # -> 68.0
```

```c
#include "si.h"
double v = 80.0 * si_unit("l/min") / si_unit("m3/h");   // 4.8
si_value me = si_constant("me");                         // me.n, me.u
```

```matlab
80*unit('l/min')/unit('m3/h')     % 4.8
res_round(3.14159, 0.0026, 2)     % '3.1416 ± 0.0026'
[val, unc] = cons('me');
```

```
' Excel, une fois SI.xlam chargé (voir vba/README.md)
=siread("80 l/min"; "m3/h")       ' 4.8
=res_round(A1; B1; 2)
=constante("me")
```

## Limites communes aux 4 langages (héritées de l'original)

- Puissance entière entre 2 et 6 collée à l'unité (`"m2"`, `"s3"`, …).
- Pas de détection d'erreur dimensionnelle : convertir des Bq/m³ en hp/in
  ne lève aucune erreur.
- Symboles produit : `.` ou `*` ; symbole quotient : `/`.
- Température **hors** de `unit()` — passer par `CtoK`/`CtoF`/`FtoC`/
  `FtoK`/`KtoC`/`KtoF` : une échelle de température a un décalage
  d'origine, pas seulement un facteur multiplicatif.
- `res_round` formate en virgule fixe (comme `Application.Fixed` en VBA) :
  illisible pour des ordres de grandeur extrêmes (ex. une masse en kg à
  10⁻³¹ près). Pour ces cas, passer par `significande`/`prefixe`
  (Python/C/Matlab) ou `bestUnit`/`best_unit` (VBA/Python/C), qui
  choisissent un préfixe adapté avant d'arrondir — voir les exemples de
  `SI_aide.xlsx` §4 de `docs/RECONCILIATION.md`.

## Corrections apportées lors de la réconciliation (résumé)

Le détail complet, avec la méthode de vérification pour chacune, est dans
[`docs/RECONCILIATION.md`](docs/RECONCILIATION.md). En bref :

- `"°"` (degré) fonctionne maintenant comme alias de `"deg"` — bogué dans
  le VBA d'origine (Python/C/Matlab uniquement ; `vba/` reproduit
  l'anomalie telle quelle, documentée).
- `"in"` (pouce) et `"t"` (tonne) réactivées — désactivées par erreur dans
  certaines sources, cassant la chaîne impériale de longueur pour `"in"`.
- `"dr"` (dram) corrigé : `27 + 11/32` grains, pas `27 * 11/32` (un `+`
  manquant, qui faussait `oz`/`lb` d'un facteur ≈2,95 dans les fichiers
  Matlab reçus).
- `"J"` (joule) rendu dimensionnellement correct (`kg.m²/s²`) — sans
  conséquence numérique dans ce système où les unités de base valent 1.
- `res_round` : l'incertitude est arrondie **par excès** (comme
  `Application.RoundUp` en VBA, jamais au plus proche comme le faisaient
  les deux `res_round.m` reçus), et `nb_chif` peut être négatif (grosse
  incertitude → arrondi à la dizaine/centaine).
- `KtoF` ajoutée côté Matlab (existait en VBA, absente des fichiers `.m`
  reçus) ; `significande`/`exposant`/`prefixe` également ajoutées côté
  Matlab, pour la cohérence avec Python/C (n'existaient qu'en VBA).
- Encodage des fichiers `.m` uniformisé en UTF-8 (deux étaient en
  ISO-8859-1).

## Tests

```bash
# Python
cd python && python3 tests/test_si.py

# C
cd c && make test

# Matlab / Octave
cd matlab/tests && octave-cli --eval "test_si"
```

Les 3 suites recoupent les mêmes valeurs de référence, extraites des
formules déjà évaluées par Excel dans `SI_aide.xlsx` (détail dans
`docs/RECONCILIATION.md` §4) — pas seulement une cohérence interne entre
langages, mais un ancrage sur le comportement réel du classeur original.
