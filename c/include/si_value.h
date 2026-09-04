/*
 * si_value.h — nombre avec incertitude-type associée (n ± u), et
 * propagation d'incertitude par la méthode standard (dérivées partielles
 * en quadrature, hypothèse de grandeurs indépendantes).
 *
 * Réécriture en C99 pur : l'ancien `value.h` (prototype C++ 2013) était un
 * template `value<scalar>` avec surcharge d'opérateurs, qui n'existe pas
 * en C. Ce fichier reprend les mêmes formules de propagation que
 * `value.h`/`value.m`, exposées comme des fonctions nommées sur un simple
 * struct (voir docs/RECONCILIATION.md §3.5 pour la discussion de ce choix).
 *
 *     si_value a = si_v(3.0, 0.1);
 *     si_value b = si_v(2.0, 0.05);
 *     si_value p = siv_mul(a, b);   // p.n == 6.0
 */
#ifndef SI_VALUE_H
#define SI_VALUE_H

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    double n;   /* valeur nominale */
    double u;   /* incertitude-type */
} si_value;

/* Construction */
static inline si_value si_v(double n, double u) { si_value r; r.n = n; r.u = u; return r; }
static inline si_value si_vn(double n)          { return si_v(n, 0.0); }

/* Arithmétique */
si_value siv_add(si_value a, si_value b);
si_value siv_sub(si_value a, si_value b);
si_value siv_mul(si_value a, si_value b);
si_value siv_div(si_value a, si_value b);
si_value siv_neg(si_value a);
si_value siv_abs(si_value a);
si_value siv_pow(si_value a, double p);

/* Raccourcis avec un scalaire nu (équivalent à siv_mul(a, si_vn(s)), etc.) */
si_value siv_mul_s(si_value a, double s);
si_value siv_div_s(si_value a, double s);
si_value siv_add_s(si_value a, double s);
si_value siv_sub_s(si_value a, double s);

/* Comparaisons (sur la valeur nominale, comme value.m) */
int siv_lt(si_value a, si_value b);
int siv_le(si_value a, si_value b);
int siv_gt(si_value a, si_value b);
int siv_ge(si_value a, si_value b);
int siv_eq(si_value a, si_value b);

/* Incertitude relative */
double siv_urel(si_value a);

/* Fonctions mathématiques (mêmes dérivées que value.h / value.m) */
si_value siv_exp(si_value a);
si_value siv_log(si_value a);
si_value siv_log10(si_value a);
si_value siv_sqrt(si_value a);
si_value siv_cbrt(si_value a);
si_value siv_sin(si_value a);
si_value siv_cos(si_value a);
si_value siv_tan(si_value a);
si_value siv_asin(si_value a);
si_value siv_acos(si_value a);
si_value siv_atan(si_value a);
si_value siv_atan2(si_value y, si_value x);
si_value siv_sinh(si_value a);
si_value siv_cosh(si_value a);
si_value siv_tanh(si_value a);
si_value siv_asinh(si_value a);
si_value siv_acosh(si_value a);
si_value siv_atanh(si_value a);
si_value siv_erf(si_value a);
si_value siv_erfc(si_value a);

/* Agrégats */
si_value siv_sum(const si_value *values, int n);
si_value siv_mean(const si_value *values, int n);
si_value siv_max(const si_value *values, int n);
si_value siv_min(const si_value *values, int n);

/* Formatage "n ± u" dans buf (comme snprintf ; renvoie la taille requise) */
int siv_snprint(char *buf, int bufsize, si_value a);

#ifdef __cplusplus
}
#endif
#endif /* SI_VALUE_H */
