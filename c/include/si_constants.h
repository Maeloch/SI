/*
 * si_constants.h — constantes physiques avec incertitude-type, port C99 de
 * phyc.m/cons.m (voir docs/RECONCILIATION.md §3.4 : VBA garde son module
 * `constantes` allégé, sans incertitude — non porté ici, cf. section VBA).
 */
#ifndef SI_CONSTANTS_H
#define SI_CONSTANTS_H

#include "si_value.h"

#ifdef __cplusplus
extern "C" {
#endif

/* Constante physique `symbol` (ex. "me", "c", "h", ...). Si `symbol`
 * n'est pas reconnu, renvoie si_v(NAN, NAN) et remplit si_constant_error. */
si_value si_constant(const char *symbol);

extern char si_constant_error[128];

#ifdef __cplusplus
}
#endif
#endif /* SI_CONSTANTS_H */
