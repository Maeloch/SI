/*
 * si_temperature.h — 6 conversions de temperature, port C99 des fonctions
 * VBA de SystemeUnites.bas. Volontairement hors de si_unit() : une echelle
 * de temperature a un decalage d'origine, pas seulement un facteur
 * d'echelle (voir docs/RECONCILIATION.md §3.6 pour l'ecart assume avec le
 * VBA : ce port avertit sur stderr sans plafonner silencieusement a 0 K).
 */
#ifndef SI_TEMPERATURE_H
#define SI_TEMPERATURE_H

#ifdef __cplusplus
extern "C" {
#endif

double si_CtoK(double celsius);
double si_CtoF(double celsius);
double si_FtoC(double fahrenheit);
double si_FtoK(double fahrenheit);
double si_KtoC(double kelvin);
double si_KtoF(double kelvin);

#ifdef __cplusplus
}
#endif
#endif /* SI_TEMPERATURE_H */
