# Réconciliation des sources — bibliothèque SI

Ce document recense les sources reçues, les écarts trouvés entre elles, et les
décisions prises pour construire une version de référence unique, avant le
portage vers Python / C / Matlab / VBA. Il joue le même rôle que
`docs/ANOMALIES.md` dans `epicea-libs` : rien n'est corrigé silencieusement,
tout écart est tracé ici.

## 1. Sources reçues

| Source | Nature | Statut |
|---|---|---|
| `SI.xlam` (upload direct) | Complément Excel compilé | Identique octet pour octet à `SI-main.zip/SI.xlam` (MD5 égal) |
| `SI-main.zip` | Copie d'un dépôt git (`README.md`, `LICENSE` GPLv3, `SI.xlam`, `cons.m`, `phyc.m`, `res_round.m`, `unit.m`) | "Récente mais peu utilisée" (dixit l'auteur) — structure de dépôt aboutie, mais code `.m` en retard sur la version utilisée en pratique |
| `unit.m`, `cons.m`, `phyc.m`, `res_round.m`, `value.m`, `KtoC.m`, `CtoF.m`, `CtoK.m`, `FtoC.m`, `FtoK.m` (uploads isolés) | Fichiers Octave/Matlab "vécus" | `cons.m` et `phyc.m` strictement identiques à la version du zip ; `unit.m` et `res_round.m` diffèrent (voir §3) ; `value.m` et les 5 fichiers de température sont absents du zip |
| `SI_aide.xlsx` | Classeur d'aide utilisateur, avec exemples vivants (formules + valeurs mises en cache) | Sert de jeu de référence pour valider le portage (voir §4) |
| `Validation_SI.xlsx` | Fiche qualité IRSN "Constat de vérification d'un moyen informatique" (réf. SCA/1-1243/FRM-003), datée 2020-07-17 / clôturée 2020-07-27, opérateur=responsable="GDO" | **Propriété IRSN, non reproduite ici** (mention explicite sur le document). Renvoie elle-même vers `SI_aide.xlsx` comme preuve de test. Validation déclarative ("Toutes les fonctions fonctionnent comme attendu"), 1h de vérification — donc légère, pas un audit exhaustif : cohérent avec les anomalies trouvées ci-dessous, non détectées à l'époque |
| `unit.h`, `unit.hpp`, `value.h`, `G4UnitsTable.hh/.cc/.icc` | Prototype C++ isolé, project Xcode "Tester", 2013, G. Dougniaux | Code exploratoire, non abouti (voir §5) ; **`G4UnitsTable.*` est du code Geant4 Collaboration non modifié** (licence Geant4 Software License, © Geant4 Collaboration, aucune trace de personnalisation) — dépendance à ne pas reprendre |

**Licence** : `SI-main/LICENSE` place le projet sous GNU GPL v3. C'est la
licence retenue pour ce dépôt `SI` dans son ensemble (VBA compris, qui en
hérite).

**Contrôle d'intégrité olevba** : l'extraction de `SI.xlam` déclenche un
avertissement "VBA Stomping" (source ≠ p-code en cache) — pattern courant sur
les fichiers ayant transité par plusieurs versions d'Office/LibreOffice, sans
lien avec un contenu malveillant (macros strictement administratives/calcul,
confirmé à la lecture). Le code source extrait (7 modules, cf. §2) est
cohérent et corroboré par les valeurs mises en cache de `SI_aide.xlsx` (§4) :
retenu comme référence.

## 2. Contenu réel de SI.xlam (extraction olevba, 7 modules)

`ChiffreSignificatif.bas`, `SystemeUnites.bas`, `Time.bas`, `constantes.bas`,
`Divers.bas`, `ThisWorkbook.cls` (vide), `Feuil1.cls` (vide) — conforme à ce
qu'annonce `SI-main/README.md`.

## 3. Écarts entre générations de code — décisions

### 3.1 `res_round` / `nb_chif`

- **Zip** (`res_round.m`) : plancher `nb_chif = max(...,1)` (jamais négatif),
  utilise `round(x, n, 'significant')` (Matlab récent, portabilité Octave
  incertaine), arrondit l'incertitude par **arrondi au plus proche**.
- **Fichier isolé** (`res_round.m`) : pas de plancher (négatif accepté pour
  les grosses incertitudes, ex. arrondi à la dizaine), arrondi manuel par
  mise à l'échelle (compatible Octave), commentaires explicatifs, mais
  arrondit **aussi** l'incertitude au plus proche.
- **VBA** (`ChiffreSignificatif.bas`, source de vérité car réellement
  déployée) : `n` peut être négatif (`Application.Round`/`Fixed` l'acceptent
  nativement), et surtout **l'incertitude est arrondie par EXCÈS**
  (`Application.RoundUp`), jamais au plus proche.
- **Confirmé empiriquement** sur `SI_aide.xlsx` (12000 ± 100 → n=-1,
  U=RoundUp(100,-1)=100 ; 12 ± 0,1 (via significande) → n=2, cf. §4) :
  cohérent avec la lecture du code VBA.

**Décision** : la version de référence portée dans les 4 langages suit le
comportement VBA (n négatif autorisé, incertitude arrondie par excès). C'est
un **changement de comportement par rapport aux deux versions `.m`
existantes** (qui arrondissaient l'incertitude au plus proche) — signalé ici
explicitement plutôt que corrigé en silence. Le report Octave se fait par
mise à l'échelle manuelle (approche du fichier isolé), pas par
`round(...,'significant')`.

**Second bug trouvé, distinct, en corrigeant le premier** : dans les deux
`res_round.m` reçus, le nombre de chiffres affichés entre parenthèses en
`facon=1` (ex. `"12 000 (10)"`) est calculé par
`U1 = round(U * 10^max(nb_chif,0))`. L'équivalent VBA est
`Application.Fixed(u * 10^n, 0)`, donc `10^nb_chif` (qui peut être
négatif) — pas `10^max(nb_chif,0)`. Les deux coïncident tant que
`nb_chif ≥ 0`, mais divergent (facteur `10^|nb_chif|` en trop) dès qu'une
grosse incertitude donne un `nb_chif` négatif : `max(...,0)` neutralise
alors la puissance négative au lieu de l'appliquer. Vraisemblablement
introduit quand le plancher `max(nb_chif,1)` du zip a été retiré dans le
fichier isolé sans mettre à jour cette ligne en conséquence. Corrigé dans
le portage (`U1 = round(U * 10^nb_chif)`), vérifié contre
`res_round(12000,100,1) -> "12 000 (10)"` et
`res_round(12000,100,1,2) -> "12 000 (20)"`.

### 3.2 `unit()` — table des unités

- **Bug confirmé, sans conséquence numérique** : `Case "J"` vaut
  `unit("kg.m2/s")` en VBA **et** dans `unit.m` du zip — dimensionnellement
  faux (il manque un `/s`). Le fichier isolé `unit.m` corrige déjà en
  `1000*unit('g.m2/s2')`. **Sans effet observable** car toutes les unités de
  base valent exactement 1 en interne (MKSA normalisé) : n'importe quelle
  combinaison d'unités de base products/quotients vaut 1, correct ou pas.
  Corrigé dans le portage (dimensionnellement juste), documenté ici — même
  nature que l'anomalie `"°"` trouvée dans `epicea-libs`.
- **Bug réel, avec conséquence** : dans le fichier isolé `unit.m`, le cas de
  base `'in'` (pouce) est **commenté** (`%case 'in' ...`) alors que `'"'`,
  `'ft'`, `'yd'`, `'fur'`, `'mi'`, `'cu in'`, `'cu ft'`, `'cu yd'` en
  dépendent tous : toute la chaîne impériale de longueur/volume renvoie 0
  dans cette version précise. Le zip a `'in'` actif. **Corrigé** dans le
  portage (réactivé).
- **Documentation ≠ code** : `SI_aide.xlsx` (feuille "Système d'unités")
  documente `t` (tonne) comme unité de masse supportée ; le code VBA a
  `Case "t"` **commenté**, donc `unit("t")` renvoie 0 actuellement. `dyn`
  (dyne) et `psi` existent dans le code VBA mais ne sont pas documentés dans
  la feuille d'aide ; `mt` (mois) itou. **Corrigé** dans le portage (`t`
  réactivé ; `dyn`, `psi`, `mt` documentés).
- **`"°"` (degré, alias de `deg`)** : présent en VBA mais bogué (assigne la
  variable `valeur` au lieu de `res`, `res` valant alors 0 par défaut —
  identique dans son mécanisme à l'anomalie `"°"` déjà rencontrée dans
  `epicea-libs`, signée du même auteur/pattern). Absent (commenté, syntaxe
  invalide) dans `unit.hpp`/`unit.m`. **Corrigé** dans le portage (`"°"`
  fonctionne comme alias de `"deg"` dans les 4 langages).
- **Cache mémoïsé** : ajouté uniquement dans le `unit.m` isolé
  (`containers.Map`). Repris dans le portage Matlab/Octave et,
  where naturel, en Python (dict) et C (table de hachage simple ou tableau
  trié) ; sans objet en VBA (Excel mémoïse déjà les appels de fonction sur
  une même feuille/évaluation).

### 3.3 Unités impériales — bug supplémentaire trouvé en croisant VBA et Matlab

En comparant terme à terme la chaîne masse impériale (`gr`→`dr`→`oz`→`lb`) :

- **VBA et les deux `unit.m`** : `Case "dr" : res = 27 * 11 / 32 * unit("gr")`
  — soit un facteur `9,28125`. Or le dram avoirdupois vaut **27 11/32
  grains** (fraction mixte), c'est-à-dire `27 + 11/32 = 27,34375` grains :
  le `*` remplace vraisemblablement un `+` disparu à la saisie. Écart
  ≈ ×2,95.
- **Conséquence** : en VBA, `oz` est défini indépendamment en grammes
  (`28.349523125*unit("g")`, correct — 1 oz avoirdupois = 28,349523125 g) et
  `lb=16*oz` en hérite correctement : **`dr` seul est faux en VBA**, sans se
  propager. En Matlab (isolé et zip), `oz` est défini *via* `dr`
  (`oz = 16*dr`) : l'erreur sur `dr` s'y propage à `oz` **et** `lb`
  (facteur ≈×2,95 également, ex. `unit('oz')` isolé ≈ 9,62 g au lieu de
  28,35 g).
- **Corrigé** dans le portage : `dr = (27 + 11/32) * unit("gr")` dans les 4
  langages (avec cette correction, la chaîne Matlab `dr→oz→lb` redonne les
  bonnes valeurs, `oz≈28,35 g`).

  Note de précision : Matlab définit `oz` *via* la chaîne `dr`/`gr`
  (approximation `gr=64,8 mg`), quand VBA définit `oz` directement en
  grammes (`28,349523125 g`, valeur exacte) — la version Matlab, même
  corrigée, reste donc juste à ~5×10⁻⁴ près de la valeur exacte
  (résidu de l'approximation du grain, pas un bug résiduel).

**Autre écart (mineur, sans bug)** : `st` (stone), `pdl` (poundal), `lbf`
(pound-force) et `BTU` sont actifs dans `unit.m` (zip et isolé) mais
**commentés/absents en VBA**. Repris actifs dans le portage (VBA est ici en
retard sur Matlab, pas l'inverse — comme pour les conversions de
température, cf. §3.5). `°R` (Rankine) reste volontairement non exposé via
`unit()` dans les 4 langages : comme `°C`/`°F`, une échelle de température
a un décalage d'origine, pas seulement un facteur, donc n'est pas
représentable par le mécanisme purement multiplicatif de `unit()` (le code
source d'origine le laissait déjà en simple bouchon avec avertissement,
jamais vraiment implémenté).

### 3.4 Constantes physiques

- `constantes.bas` (VBA) : 12 constantes, **sans incertitude**, valeurs
  scalaires simples (`Function constante(nom) As Double`).
- `phyc.m`/`cons.m` (Matlab, identiques zip/isolé) : ~40 constantes
  **avec incertitude-type**, appuyées sur la classe `value` (voir §3.5).
- Ce ne sont pas deux ports de la même fonction : `constantes.bas` est une
  implémentation VBA volontairement plus légère (Excel ne manipule pas
  d'objet `value`), pas un sous-ensemble figé à synchroniser terme à terme.
  **Décision** : le portage traite `phyc`/`cons` (Matlab) comme la référence
  la plus complète (avec incertitudes, ~40 constantes) pour Python et C ;
  VBA garde son module `constantes` allégé tel quel (12 constantes, sans
  incertitude), cohérent avec l'usage direct en cellule de feuille de calcul.

  Écart mineur trouvé en testant le portage : `pi` est saisi avec 14
  chiffres dans `constantes.bas` (`3.14159265358979`) contre 20 dans
  `phyc.m` (`3.14159265358979323846`, redondant au-delà de la précision
  d'un double) — les deux arrondissent au double le plus proche à
  ~3×10⁻¹⁵ près l'un de l'autre. Écart réel, préexistant entre les deux
  sources d'origine ; sans conséquence pratique, non « corrigé » (les deux
  valeurs sont conservées telles quelles dans leur langage respectif).

**Incohérence interne trouvée dans `phyc.m`** : chaque branche du
`switch` affecte à la fois `val = value(...)` (qui propage correctement
l'incertitude via la classe `value`) **et** une variable `unc` distincte,
recopiée à la main. `cons.m` n'utilise jamais cette 2e sortie manuelle
(`unc = tmp.u`, c'est-à-dire le champ de l'objet `value`) — mais un appel
direct `[v,u] = phyc(...)` la renvoie telle quelle, et pour au moins un cas
(`GF`, qui compose `value(...)` avec `(hbar*c)^3`), cette valeur manuelle
ne correspond pas à `v.u` réellement propagé. Sans conséquence via `cons`
(seul point d'entrée utilisé dans le reste des fichiers reçus) ; les
portages Python/C n'exposent qu'une seule source de vérité (`Value.u` /
`si_value.u`, propagée), donc la question ne se pose pas pour eux — signalé
ici pour mémoire, au cas où `phyc.m` serait appelé directement ailleurs.

### 3.5 Encapsulation `value` (nominal + incertitude)

- `value.m` (Matlab, upload isolé) : classe complète, opérateurs
  arithmétiques, trigonométrie, hyperboliques, exp/log/sqrt/pow, erf/erfc,
  agrégats (sum/mean/min/max). **Absente du zip** — c'est la limitation que
  le `README.md` du zip documente lui-même ("`phyc.m` et `cons.m` s'appuient
  sur une fonction/classe `value(...)` ... qui n'est pas incluse"). Réintégrée
  telle quelle dans le portage Matlab/Octave.
- `value.h` (C++, prototype 2013) : classe **template** `value<scalar>`,
  assez complète (arithmétique, trig, hyperboliques, exp/log/pow/sqrt/cbrt,
  erf/erfc, flux `<<`) mais en C++, pas en C. Le cahier des charges demande
  explicitement un `.h` **pour C** : en C standard, la surcharge d'opérateurs
  n'existe pas. **Décision** : réécriture en C99 pur — `struct si_value {
  double n, u; }` + fonctions nommées (`si_add`, `si_mul`, `si_pow`, `si_sqrt`,
  …) reprenant exactement les mêmes formules de propagation d'incertitude que
  `value.h`/`value.m` (dérivées partielles en quadrature). `value.h` reste en
  référence dans `docs/` mais n'est pas repris tel quel.
- `unit.h`/`unit.hpp` (C++, 2013) : dépendent de Geant4/CLHEP
  (`SystemOfUnits.h`, `PhysicalConstants.h`, `G4UnitsTable.hh`) pour les
  valeurs d'unités de base. **Décision** : le C de ce dépôt est
  **autonome, sans dépendance externe** (comme VBA/Matlab : unités de base
  = 1.0 en interne), pour rester cohérent avec les 3 autres langages et
  éviter d'entraîner la licence Geant4 Software License dans un dépôt GPLv3
  par ailleurs indépendant. `unit.h` contient par ailleurs du code mort
  (fonctions `units`/`prefix` entières commentées) et un bug de boucle dans
  `splitName` (itère sur `names.size()` juste après l'avoir vidé — ne
  boucle jamais) : non repris.
- **VBA** : pas d'équivalent `value` proposé. La surcharge d'opérateurs
  n'existe pas nativement et les fonctions VBA de ce classeur renvoient déjà
  soit un scalaire (`unit`, `constante`), soit une paire/matrice
  (`res_round` en `facon=0`, `significande`) directement exploitable sur une
  feuille de calcul — un objet `value` y ajouterait de la friction sans
  bénéfice réel en usage tableur. Non fait ; noté ici comme choix assumé,
  pas comme oubli.

### 3.6 Conversions de température

Les 6 fonctions (`CtoK`, `CtoF`, `FtoC`, `FtoK`, `KtoC`, `KtoF`) existent
toutes les 6 en VBA (`SystemeUnites.bas`). Seules 5 étaient présentes côté
Matlab isolé (`KtoF.m` manquant) — ajoutée dans le portage, par composition
(`KtoF = CtoF(KtoC(x))`) à l'identique de VBA.

Écart de comportement à la limite du zéro absolu : VBA `CtoK`/`FtoK`
**plafonnent silencieusement à 0 K** (`Application.Max(...,0)`) ; les `.m`
isolés **avertissent mais renvoient la valeur négative telle quelle**.
**Décision** : le portage avertit *et* ne plafonne pas silencieusement (plus
sûr : ne masque pas une erreur de saisie), donc s'aligne sur le comportement
Matlab isolé plutôt que VBA sur ce point précis — signalé ici comme la seule
divergence assumée par rapport au VBA déployé.

## 4. Jeu de valeurs de référence (extrait de `SI_aide.xlsx`, formules + valeurs mises en cache)

Utilisé comme jeu de tests de non-régression multi-langage (`tests/reference_values`).

| Appel | Résultat attendu |
|---|---|
| `constante("pi"..."NA")` | 12 valeurs, voir feuille "Constantes" — reprises telles quelles |
| `significande(12000)` | `(1.2, 0, 4)` |
| `significande(12000, multiple_de_trois=True)` | `(12, 0, 3)` |
| `significande(12000, 100)` | `(1.2, 0.01, 4)` |
| `significande(12000, 100, True)` | `(12, 0.1, 3)` |
| `exposant(12000)` / `exposant(12000, True)` | `4` / `3` |
| `prefixe(4)` | `""` (4 n'est pas un exposant "préfixable" : ni multiple de 3, ni dans [-2,2]) |
| `prefixe(3)` | `"k"` |
| `res_round(12000, 100)` (facon=0, 1er élément) | `"12 000"` |
| `res_round(12000, 100, 1)` | `"12 000 (10)"` |
| `res_round(12000, 100, 2)` | `"12 000 ± 100"` |
| `res_round(12000, 100, 1, 2)` | `"12 000 (20)"` |
| `res_round(12000, 100, 2, 2, True)` | `"12 000 ± 200 (k=2)"` |
| `res_round(12, 0.1, 2, 2, False)` puis `+ " " + prefixe(3) + "g/cm3"` | `"12,00 ± 0,20 kg/cm3"` |

Formats ci-dessus donnés en séparateur décimal **virgule** (convention VBA
`toFrench`, cellules françaises) ; les ports Python/C/Matlab utilisent le
point comme séparateur décimal par défaut (convention de chacun de ces
langages), la conversion `toFrench` étant proposée en option plutôt
qu'imposée. Voir README de chaque langage.

## 5. Fichiers non repris tels quels

- `unit.h`, `unit.hpp`, `G4UnitsTable.hh/.cc/.icc` : conservés uniquement en
  référence historique (non copiés dans ce dépôt) — prototype C++ 2013
  abandonné, dépendant de Geant4/CLHEP, partiellement mort/incohérent (deux
  variantes de `value` incompatibles entre `unit.h` et `unit.hpp`).
- `Time.bas` (`LocalToUTC`) : référence un type `TIME_ZONE_INFORMATION` et un
  appel `GetTimeZoneInformation` (API Windows) **sans aucune déclaration
  `Declare`** dans le classeur, et utilise `StartTime` alors que le
  paramètre s'appelle `LocalTime` — anomalie déjà documentée dans le
  `README.md` du zip lui-même. Fonction non exécutable en l'état ; reprise
  telle quelle dans `vba/source/` (référence) mais **non portée** dans les
  3 autres langages (hors-sujet unités/incertitudes, et cassée de toute
  façon).
- `Divers.bas` (utilitaires colonnes Excel `ALPHABET`/`columnToNum`/
  `columnToLetter`) : spécifique à l'API Excel (objets `Range`), non porté.
