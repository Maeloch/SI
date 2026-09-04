# SI — Matlab / Octave

```matlab
addpath('matlab')
cd matlab/tests; test_si   % 31/31 tests, recoupés contre SI_aide.xlsx
```

```matlab
80*unit('l/min')/unit('m3/h')     % 4.8
res_round(3.14159, 0.0026, 2)     % '3.1416 ± 0.0026'
[val, unc] = cons('me');
CtoF(20)                          % 68.0
```

`unit.m`, `cons.m`, `phyc.m`, `res_round.m`, `value.m` viennent des
fichiers reçus (réconciliés — voir
[`../docs/RECONCILIATION.md`](../docs/RECONCILIATION.md)) ; `KtoF.m`,
`significande.m`, `exposant.m`, `prefixe.m` ont été ajoutées pour la
cohérence avec Python/C (elles n'existaient qu'en VBA dans les sources
reçues).
