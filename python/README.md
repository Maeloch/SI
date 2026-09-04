# SI — paquet Python

```bash
python3 tests/test_si.py     # 19/19 tests, recoupés contre SI_aide.xlsx
```

```python
import sys; sys.path.insert(0, "python")  # ou: pip install -e python/
import si

80 * si.unit("l/min") / si.unit("m3/h")   # 4.8
si.res_round(3.14159, 0.0026, facon=2)    # '3.1416 ± 0.0026'
si.constant("me")                          # Value(n=9.10938291e-31, u=4e-40)
si.CtoF(20)                                # 68.0
```

Modules : `value.py` (nominal ± incertitude), `units.py` (parseur
d'unités), `constants.py` (~40 constantes physiques), `rounding.py`
(arrondi métrologique, notation scientifique), `temperature.py` (6
conversions). Voir [`../docs/RECONCILIATION.md`](../docs/RECONCILIATION.md)
pour le détail des choix de portage et des anomalies trouvées dans les
sources d'origine.
