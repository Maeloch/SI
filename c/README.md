# SI — bibliothèque C99

```bash
make test     # 37/37 tests, recoupés contre SI_aide.xlsx
```

```c
#include "si.h"

double v = 80.0 * si_unit("l/min") / si_unit("m3/h");   // 4.8

char buf[64];
si_res_round(buf, sizeof buf, 3.14159, 0.0026, SI_FMT_V_PM_U, 1, 0, "", 0);
// buf == "3.1416 ± 0.0026"

si_value me = si_constant("me");   // me.n, me.u
double f = si_CtoF(20.0);          // 68.0
```

En C99 pur (pas de dépendance externe — l'ancien prototype C++ de 2013
dépendait de Geant4/CLHEP, non repris, voir
[`../docs/RECONCILIATION.md`](../docs/RECONCILIATION.md) §3.5). Le type
`si_value` (`struct { double n, u; }`) remplace l'ancien template C++
`value<scalar>` : le C ne permettant pas la surcharge d'opérateurs, les
opérations sont des fonctions nommées (`siv_add`, `siv_mul`, `siv_sqrt`,
…) plutôt que des opérateurs `+`/`*`.

`make` produit `libsi.a` ; headers dans `include/`, sources dans `src/`.
