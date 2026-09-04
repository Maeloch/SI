# SI — module VBA (SI.xlam)

Complément Excel d'origine (G. Dougniaux, v1 : 2016-03-02, v2 : 2019-02-22)
— le seul des 4 langages qui n'a pas été réécrit : le code source ci-dessous
est celui réellement contenu dans `SI.xlam` (extrait avec
[olevba](https://github.com/decalage2/oletools), pas retapé à la main).
Voir `docs/RECONCILIATION.md` à la racine du dépôt pour la comparaison
détaillée avec les 3 autres langages.

## Contenu

- `SI.xlam` — le classeur compilé, tel que reçu.
- `source/` — les 7 modules extraits, un fichier par module :

| Module | Rôle | Statut |
|---|---|---|
| `SystemeUnites.bas` | `unit`, `prefix`, `siread`, les 6 conversions de température | Fonctionnel, une anomalie connue (`"°"`, voir plus bas) |
| `ChiffreSignificatif.bas` | `res_round`, `nb_chif`, `significande`, `exposant`, `prefixe`, `bestUnit` | Fonctionnel — source de vérité pour le comportement de `res_round` (voir `docs/RECONCILIATION.md` §3.1) |
| `constantes.bas` | `constante(nom)` — 12 constantes physiques, **sans incertitude** | Fonctionnel, volontairement plus léger que `phyc.m`/`cons.m` (voir §3.4) |
| `Divers.bas` | `ALPHABET`, `columnToNum`, `columnToLetter` — utilitaires colonnes Excel | Fonctionnel, spécifique à l'API Excel (objets `Range`) : non porté aux 3 autres langages |
| `Time.bas` | `LocalToUTC` | **Non exécutable en l'état** — voir plus bas |
| `ThisWorkbook.cls`, `Feuil1.cls` | — | Vides |

## Anomalies connues, non corrigées ici

Ce dossier reproduit le classeur tel qu'il existe ; il ne « corrige » rien
(contrairement à Python/C/Matlab, qui portent une version réconciliée —
voir `docs/RECONCILIATION.md` pour le détail de chaque point) :

- **`"°"`** (dans `SystemeUnites.bas`, fonction privée `units`) assigne la
  variable `valeur` au lieu de `res` : `unit("°")` renvoie `0` au lieu du
  facteur attendu. Sans effet observé aujourd'hui (aucun autre appel ne
  passe par ce cas), mais bogué.
- **`'in'`** (pouce) : active dans ce classeur (contrairement à un des
  `unit.m` reçus séparément où elle était commentée).
- **`'t'`** (tonne) : **commentée** dans ce classeur — `unit("t")` renvoie
  `0`, alors que `SI_aide.xlsx` la documente comme unité supportée.
- **`'dr'`** (dram) : `27 * 11 / 32` au lieu de `27 + 11/32` grains (un `+`
  probablement disparu à la saisie) — écart ≈ ×2,95. Sans conséquence sur
  `oz`/`lb` ici (définis indépendamment en grammes), contrairement à la
  version Matlab où l'erreur se propage.
- **`Time.bas` / `LocalToUTC`** : référence un type `TIME_ZONE_INFORMATION`
  et une fonction `GetTimeZoneInformation` (API Windows) sans aucune
  déclaration `Declare` dans le classeur, et utilise une variable
  `StartTime` qui ne correspond à aucun paramètre déclaré (le paramètre
  s'appelle `LocalTime`). Ne devrait pas s'exécuter en l'état — anomalie
  déjà documentée dans le `README.md` du dépôt `SI-main` d'origine.
- **Intégrité olevba** : l'extraction déclenche un avertissement « VBA
  Stomping » (code source ≠ p-code mis en cache) — pattern courant sur un
  fichier ayant transité par plusieurs versions d'Office/LibreOffice, sans
  lien avec un contenu malveillant (macros strictement
  administratives/calcul). Le code source extrait est cohérent et
  corroboré par les valeurs mises en cache de `SI_aide.xlsx` (voir
  `docs/RECONCILIATION.md` §4) : retenu comme référence.

## Pas d'équivalent `value` (nominal + incertitude) en VBA

Contrairement à Python/C/Matlab, ce dossier n'introduit pas de type
« value » encapsulant une incertitude. Deux raisons : VBA ne permet pas la
surcharge d'opérateurs (un objet `value` n'apporterait que de la friction,
pas l'ergonomie `a + b` des 3 autres langages), et les fonctions de ce
classeur exposent déjà directement ce dont une cellule Excel a besoin —
soit un scalaire (`unit`, `constante`), soit une paire ou une matrice
directement exploitable sur une feuille (`res_round` en `facon=0`,
`significande`). Voir `docs/RECONCILIATION.md` §3.5 pour la discussion
complète.

## Installation

Fichier → Options → Compléments → « Compléments Excel » (en bas) →
Atteindre… → Parcourir → sélectionner `SI.xlam` → cocher la case → OK.
Les fonctions deviennent alors disponibles dans toutes les feuilles de
calcul (`=unit("l/min")`, `=siread("80 l/min";"m3/h")`,
`=res_round(A1;B1;2)`, `=constante("me")`, …).
