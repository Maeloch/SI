/*
 * si_units.h — gestion des unités, port C99 de SystemeUnites.bas / unit.m,
 * réconciliés (voir docs/RECONCILIATION.md). Système MKSA interne : toutes
 * les unités de base valent 1.0 (m, kg, s, A, K, mol, cd, rad, sr).
 *
 *     80.0 * si_unit("l/min");                 // 80 L/min en m3/s
 *     80.0 * si_unit("l/min") / si_unit("m3/h"); // 80 L/min en m3/h
 *
 * En cas d'unité inconnue, si_unit() renvoie NAN et positionne
 * si_unit_error (voir ci-dessous) plutôt que d'interrompre le programme
 * (pas d'exceptions en C) — vérifier isnan(résultat) si le nom peut être
 * incertain (saisie utilisateur, etc).
 */
#ifndef SI_UNITS_H
#define SI_UNITS_H

#ifdef __cplusplus
extern "C" {
#endif

/* Facteur de conversion vers l'unité de base MKSA. NAN + si_unit_error
 * rempli si `unit_string` n'est pas reconnue. */
double si_unit(const char *unit_string);

/* Dernier message d'erreur si_unit() (valide juste après un appel ayant
 * renvoyé NAN). Buffer interne statique, non thread-safe (comme le reste
 * de cette petite lib — voir README pour la portée visée). */
extern char si_unit_error[128];

/* "valeur unité" (ex. "80 l/min") -> conversion vers new_unit. */
double si_siread(const char *text, const char *new_unit);

/* Facteur du prefixe eventuellement porte par `unit_name` (ex. "kg" -> 1,
 * "km" -> 1000). Expose pour si_best_unit (si_rounding.c) ; equivalent de
 * `prefix()`/`Prefix()` en VBA/Matlab. */
double si_prefix_factor(const char *unit_name);

/* Vide le cache mémoïsé des facteurs déjà résolus (utile en test). */
void si_unit_clear_cache(void);

#ifdef __cplusplus
}
#endif
#endif /* SI_UNITS_H */
