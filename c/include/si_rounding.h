/*
 * si_rounding.h — arrondi métrologique (LNHB/04-13) et notation
 * scientifique/ingénieur, port C99 de ChiffreSignificatif.bas (source de
 * vérité — voir docs/RECONCILIATION.md §3.1 pour l'écart assumé avec
 * res_round.m : incertitude arrondie par excès, n peut être négatif).
 */
#ifndef SI_ROUNDING_H
#define SI_ROUNDING_H

#ifdef __cplusplus
extern "C" {
#endif

/* Nombre de decimales a conserver (peut etre negatif). */
int si_nb_chif(double incertitude);

typedef enum {
    SI_FMT_VU_PAIR   = 0,  /* -> deux buffers separes (voir si_res_round_pair) */
    SI_FMT_V_PARENS_U = 1, /* "V (u)" */
    SI_FMT_V_PM_U     = 2, /* "V ± U" (defaut) */
    SI_FMT_V_ONLY     = -1,
    SI_FMT_U_ONLY     = -2,
} si_round_format;

/* Ecrit dans buf (taille bufsize) la representation formatee de
 * `resultat`±`incertitude` selon `facon` (voir si_round_format). `locale`:
 * 0 = anglo-saxon (point decimal), 1 = francais (virgule decimale,
 * espace milliers, comme toFrench en VBA). Renvoie la longueur ecrite
 * (hors '\0'), ou -1 si facon == SI_FMT_VU_PAIR (utiliser
 * si_res_round_pair a la place). */
int si_res_round(char *buf, int bufsize, double resultat, double incertitude,
                  si_round_format facon, double elargissement, int ecrire_k,
                  const char *unite, int locale_fr);

/* Variante facon=0 : remplit v_buf et u_buf separement. */
void si_res_round_pair(char *v_buf, int v_bufsize, char *u_buf, int u_bufsize,
                        double resultat, double incertitude, int locale_fr);

/* mantisse * 10^exposant == valeur ; incertitude mise a l'echelle du meme
 * exposant. multiple_de_trois=1 -> exposant toujours multiple de 3
 * (notation ingenieur). Contrairement au VBA d'origine (boucle infinie
 * pour une valeur negative), opere sur |valeur| et restaure le signe. */
void si_significande(double valeur, double incertitude, int multiple_de_trois,
                      double *mantisse, double *incertitude_echelle, int *exposant);

int si_exposant(double valeur, int multiple_de_trois);

/* Prefixe SI associe a l'exposant (ex. 3 -> "k") ; "" si non "prefixable"
 * (ni multiple de 3, ni dans [-2,2] — comportement d'origine, pas un bug). */
const char *si_prefixe(int puissance);

/* Choisit automatiquement le meilleur prefixe pour `unite` (voir
 * docs/RECONCILIATION.md : portage mecanique, non valide empiriquement
 * comme le reste de ce fichier, faute d'exemple dans SI_aide.xlsx). */
int si_best_unit(char *buf, int bufsize, double valeur, double incertitude,
                  const char *unite, si_round_format facon, double elargissement,
                  int ecrire_k);

#ifdef __cplusplus
}
#endif
#endif /* SI_ROUNDING_H */
