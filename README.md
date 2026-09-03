# SI

Boîte à outils pour le Système international d'unités : conversion d'unités, constantes physiques et arrondi de résultats de mesure — sous forme d'un complément Excel et de fonctions Octave/MATLAB.

## Contenu du dépôt

| Fichier | Rôle |
|---|---|
| `SI.xlam` | Complément Excel (macros VBA) : mêmes fonctions que ci-dessous, utilisables directement dans une feuille de calcul |
| `unit.m` | Conversion d'une unité (avec préfixe SI) vers l'unité de base du système MKSA |
| `phyc.m` | Constantes physiques avec incertitude (type CODATA) |
| `cons.m` | Enveloppe simplifiée de `phyc.m` (renvoie `[valeur, incertitude]`) |
| `res_round.m` | Arrondi d'un résultat de mesure et de son incertitude |
| `LICENSE` | GNU GPL v3 |

Le classeur `SI.xlam` regroupe 7 modules VBA : `SystemeUnites`, `constantes`, `ChiffreSignificatif`, notation scientifique (`significande`/`exposant`/`prefixe`), `Time`, `Divers` (utilitaires de colonnes Excel) et `ThisWorkbook`/`Feuil1` (vides).

## Installation

**Excel** : Fichier → Options → Compléments → « Compléments Excel » (en bas) → Atteindre… → Parcourir → sélectionner `SI.xlam` → cocher la case → OK. Les fonctions deviennent alors disponibles dans toutes les feuilles de calcul.

**Octave / MATLAB** : placer les fichiers `.m` dans un dossier puis `addpath('chemin/vers/SI')`.

## Utilisation

### Unités — `unit(nom_unite)` (Octave/MATLAB) / `SystemeUnites` (VBA)

Renvoie le facteur de conversion vers l'unité SI de base. Gère les préfixes (`Y` à `y`), les opérateurs `.`/`*` (produit) et `/` (quotient), et les puissances entières.

```matlab
80*unit('l/min')                 % 80 L/min en m3/s
80*unit('l/min')/unit('m3/h')    % 80 L/min en m3/h
```

Sous Excel, `siread` fait la même chose directement à partir d'une chaîne de texte :
```
=siread("80 l/min"; "m3/h")
```

Unités couvertes : grandeurs SI de base et dérivées, radioactivité (`Bq`, `Ci`, `Sv`, `Gy`, `rem`), angles, énergie, et système impérial (`in`, `ft`, `lb`, `gal`, `BTU`, etc.).

### Constantes physiques — `phyc(symbole)` / `cons(symbole)` / `constante(nom)` (VBA)

```matlab
[val, unc] = phyc('me');   % masse de l'électron et son incertitude-type
```

Constantes disponibles : `pi`, `c`, `h`, `hbar`, `G`, `e`, `epsilon0`, `mu0`, `alpha`, `kB`, `NA`, `R`, `me`, `mp`, grandeurs de Planck (`P_L`, `P_M`, `P_T`, `P_Q`, `P_K`), etc.

### Arrondi métrologique — `res_round(valeur, incertitude, ...)`

Arrondit une valeur et son incertitude au nombre de chiffres significatifs adapté (méthode de la note technique LNHB/04-13, Bé/Blanchis/Dulieu), avec plusieurs formats de sortie et un facteur d'élargissement `k` optionnel.

```matlab
res_round(3.14159, 0.0026)      % '3,142 ± 0,003'
res_round(3.14159, 0.0026, 1)   % '3.142 (3)'
```

### Autres fonctions VBA

- `significande`, `exposant`, `prefixe` : notation scientifique/ingénieur et préfixe SI correspondant.
- `Divers` : `ALPHABET`, `columnToNum`, `columnToLetter` — conversions lettre ↔ numéro de colonne Excel.
- `Time` : `LocalToUTC` — conversion heure locale → UTC (voir limitation ci-dessous).

## Différences entre les deux implémentations

La version VBA (`SystemeUnites.bas`) est un peu plus complète que `unit.m` : elle ajoute les conversions de température (`CtoK`, `CtoF`, `FtoC`, `FtoK`, `KtoC`, `KtoF`), la fonction `siread`, et quelques unités de plus (`‰`, `°` en accès direct). Ces ajouts ne sont pas encore répercutés côté Octave/MATLAB.

## Limitations connues

- `phyc.m` et `cons.m` s'appuient sur une fonction/classe `value(...)` (valeur + incertitude avec surcharge d'opérateurs) qui n'est pas incluse dans ce dépôt.
- Dans le module `Time`, `LocalToUTC` référence un type `TIME_ZONE_INFORMATION` et une fonction `GetTimeZoneInformation` (API Windows) sans qu'aucune déclaration `Declare` ne soit présente dans le classeur, et utilise une variable `StartTime` qui ne correspond à aucun paramètre déclaré (le paramètre s'appelle `LocalTime`). En l'état, cette fonction ne devrait pas s'exécuter.
- `unit.m` et `res_round.m` sont encodés en ISO-8859-1 plutôt qu'en UTF-8 ; les caractères accentués peuvent mal s'afficher selon l'éditeur.

## Licence

GNU General Public License v3.0 — voir [`LICENSE`](LICENSE).

## Auteur

G. Dougniaux, d'après l'en-tête de version du module `SystemeUnites` (v1 : 2016, v2 : 2019).
