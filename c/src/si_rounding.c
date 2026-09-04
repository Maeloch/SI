#include "si_rounding.h"
#include "si_units.h"
#include <math.h>
#include <string.h>
#include <stdio.h>

int si_nb_chif(double incertitude) {
    return -1 - (int)floor(log10(incertitude / 50.0));
}

/* Arrondi "moitie s'eloigne de zero" (comme Excel ROUND), n peut etre < 0.
 * Petite marge epsilon pour attenuer les artefacts de la base binaire
 * (ex. 0.5 parfois representee ...4999999994) : pragmatique plutot que
 * decimal-exact (Excel/VBA sont eux-memes des doubles IEEE754). */
static double round_half_away(double x, int n) {
    if (x == 0.0) return 0.0;
    double factor = pow(10.0, n);
    double scaled = x * factor;
    double r = (scaled >= 0) ? floor(scaled + 0.5 + 1e-9) : ceil(scaled - 0.5 - 1e-9);
    return r / factor;
}

/* Arrondi "toujours vers l'exterieur" (comme Excel ROUNDUP). */
static double round_up_away(double x, int n) {
    if (x == 0.0) return 0.0;
    double factor = pow(10.0, n);
    double scaled = x * factor;
    double r = (scaled >= 0) ? ceil(scaled - 1e-9) : floor(scaled + 1e-9);
    return r / factor;
}

/* Insere des virgules tous les 3 chiffres dans la partie entiere de `in`
 * (deja formatee en virgule fixe par snprintf %.*f) -> `out`. */
static void insert_thousands(const char *in, char *out, int outsize) {
    int neg = (in[0] == '-');
    const char *intstart = in + (neg ? 1 : 0);
    const char *dot = strchr(intstart, '.');
    int intlen = dot ? (int)(dot - intstart) : (int)strlen(intstart);

    int pos = 0;
    if (neg && pos < outsize - 1) out[pos++] = '-';
    for (int i = 0; i < intlen && pos < outsize - 1; i++) {
        if (i > 0 && (intlen - i) % 3 == 0) out[pos++] = ',';
        if (pos < outsize - 1) out[pos++] = intstart[i];
    }
    if (dot) {
        for (const char *r = dot; *r && pos < outsize - 1; r++) out[pos++] = *r;
    }
    out[pos] = '\0';
}

/* Reproduit Application.Fixed(x, n) : n decimales affichees (0 si n<0),
 * separateur de milliers virgule (style anglo-saxon ; voir to_french). */
static void format_fixed(double x, int n, char *out, int outsize) {
    int ndisp = n > 0 ? n : 0;
    char tmp[64];
    snprintf(tmp, sizeof(tmp), "%.*f", ndisp, x);
    insert_thousands(tmp, out, outsize);
}

/* "," -> " " (milliers) puis "." -> "," (decimale), comme toFrench (VBA). */
static void to_french(char *s) {
    for (char *p = s; *p; p++) if (*p == ',') *p = ' ';
    for (char *p = s; *p; p++) if (*p == '.') *p = ',';
}

void si_significande(double valeur, double incertitude, int multiple_de_trois,
                      double *mantisse, double *incertitude_echelle, int *exposant) {
    if (valeur == 0.0) {
        *mantisse = 0.0; *incertitude_echelle = 0.0; *exposant = 0;
        return;
    }
    double sign = (valeur < 0) ? -1.0 : 1.0;
    double r0 = fabs(valeur);
    int r2 = 0;
    double step = multiple_de_trois ? 1000.0 : 10.0;
    double low  = multiple_de_trois ? 1000.0 : 10.0;
    int estep = multiple_de_trois ? 3 : 1;

    while (r0 >= low)  { r0 /= step; r2 += estep; }
    while (r0 <= 1.0)  { r0 *= step; r2 -= estep; }

    *mantisse = sign * r0;
    *incertitude_echelle = incertitude * pow(10.0, -r2);
    *exposant = r2;
}

int si_exposant(double valeur, int multiple_de_trois) {
    double m, u; int e;
    si_significande(valeur, 0.0, multiple_de_trois, &m, &u, &e);
    return e;
}

const char *si_prefixe(int puissance) {
    switch (puissance) {
        case 24: return "Y";  case 21: return "Z";  case 18: return "E";
        case 15: return "P";  case 12: return "T";  case  9: return "G";
        case  6: return "M";  case  3: return "k";  case  2: return "h";
        case  1: return "da"; case -1: return "d";  case -2: return "c";
        case -3: return "m";  case -6: return "\xC2\xB5"; /* µ */
        case -9: return "n";  case -12: return "p"; case -15: return "f";
        case -18: return "a"; case -21: return "z"; case -24: return "y";
        default: return "";
    }
}

void si_res_round_pair(char *v_buf, int v_bufsize, char *u_buf, int u_bufsize,
                        double resultat, double incertitude, int locale_fr) {
    int n = si_nb_chif(incertitude);
    double v = round_half_away(resultat, n);
    double u = round_up_away(incertitude, n);
    format_fixed(v, n, v_buf, v_bufsize);
    format_fixed(u, n, u_buf, u_bufsize);
    if (locale_fr) { to_french(v_buf); to_french(u_buf); }
}

int si_res_round(char *buf, int bufsize, double resultat, double incertitude,
                  si_round_format facon, double elargissement, int ecrire_k,
                  const char *unite, int locale_fr) {
    if (facon == SI_FMT_VU_PAIR) return -1; /* utiliser si_res_round_pair */

    int n = si_nb_chif(incertitude);
    double v = round_half_away(resultat, n);
    double u = round_up_away(elargissement * incertitude, n);

    char vs[64], us[64], us_digits[64];
    format_fixed(v, n, vs, sizeof(vs));
    format_fixed(u, n, us, sizeof(us));
    format_fixed(u * pow(10.0, n), 0, us_digits, sizeof(us_digits));

    char raw[256];
    switch (facon) {
        case SI_FMT_V_PARENS_U:
            snprintf(raw, sizeof(raw), "%s (%s)", vs, us_digits);
            break;
        case SI_FMT_V_PM_U:
            snprintf(raw, sizeof(raw), "%s \xC2\xB1 %s", vs, us); /* ± UTF-8 */
            break;
        case SI_FMT_V_ONLY:
            snprintf(raw, sizeof(raw), "%s", vs);
            break;
        case SI_FMT_U_ONLY:
            snprintf(raw, sizeof(raw), "%s", us);
            break;
        default:
            return -1;
    }

    char withk[300];
    if (ecrire_k && (facon == SI_FMT_V_PARENS_U || facon == SI_FMT_V_PM_U)) {
        char kbuf[32];
        if (elargissement == (long)elargissement)
            snprintf(kbuf, sizeof(kbuf), " (k=%ld)", (long)elargissement);
        else
            snprintf(kbuf, sizeof(kbuf), " (k=%g)", elargissement);
        snprintf(withk, sizeof(withk), "%s%s", raw, kbuf);
    } else {
        snprintf(withk, sizeof(withk), "%s", raw);
    }

    char full[340];
    if (unite && unite[0] != '\0')
        snprintf(full, sizeof(full), "%s %s", withk, unite);
    else
        snprintf(full, sizeof(full), "%s", withk);

    if (locale_fr) to_french(full);

    int len = (int)strlen(full);
    snprintf(buf, (size_t)bufsize, "%s", full);
    return len;
}

int si_best_unit(char *buf, int bufsize, double valeur, double incertitude,
                  const char *unite, si_round_format facon, double elargissement,
                  int ecrire_k) {
    if (incertitude <= 0) incertitude = valeur * 0.05;
    const char *u_in = (unite && unite[0]) ? unite : "#";

    double uf = si_unit(u_in);
    double m, u_scaled; int exp10;
    si_significande(valeur * uf, incertitude * uf, 1, &m, &u_scaled, &exp10);

    double t2 = si_prefix_factor(u_in);
    char u[32];
    size_t ulen = strlen(u_in);
    if (t2 == 1.0) {
        snprintf(u, sizeof(u), "%s", u_in);
    } else if (t2 == 10.0) {
        size_t keep = ulen > 2 ? ulen - 2 : 1;
        snprintf(u, sizeof(u), "%s", u_in + (ulen - keep));
    } else {
        size_t keep = ulen > 1 ? ulen - 1 : 1;
        snprintf(u, sizeof(u), "%s", u_in + (ulen - keep));
    }

    size_t ulen2 = strlen(u);
    if (ulen2 > 0 && u[ulen2 - 1] == 'g') exp10 += 3;
    if (strcmp(u, "kg") == 0) snprintf(u, sizeof(u), "g");

    char body[256];
    si_res_round(body, sizeof(body), m, u_scaled, facon, elargissement, 0, "", 0);

    if (facon > 0 && ecrire_k) {
        char kbuf[32];
        if (elargissement == (long)elargissement)
            snprintf(kbuf, sizeof(kbuf), " (k=%ld)", (long)elargissement);
        else
            snprintf(kbuf, sizeof(kbuf), " (k=%g)", elargissement);
        return snprintf(buf, (size_t)bufsize, "%s %s%s%s", body, si_prefixe(exp10), u, kbuf);
    }
    return snprintf(buf, (size_t)bufsize, "%s %s%s", body, si_prefixe(exp10), u);
}
