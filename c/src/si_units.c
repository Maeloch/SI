#include "si_units.h"
#include <math.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <ctype.h>

char si_unit_error[128] = "";

#define SI_PI 3.14159265358979
#define SI_C  299792458.0
#define SI_E  1.602176487e-19

/* unites de base MKSA : toutes = 1 en interne */
#define METRE 1.0
#define KILOGRAM 1.0
#define SECOND 1.0
#define AMPERE 1.0
#define KELVIN 1.0
#define MOLE 1.0
#define CANDELA 1.0
#define RADIAN 1.0
#define STERADIAN 1.0

static double base_units(const char *name);
static double prefix(const char *name);

/* --------------------------------------------------------------------
 * Table des unites de base (portage de la fonction privee VBA `units` /
 * Matlab `units`). if/else-if a la place d'une table de hachage : comme
 * le Select Case/switch d'origine, seule la branche qui matche est
 * evaluee (pas d'equivalent au piege des dict litteraux Python, cf.
 * units.py) ; simple et suffisant pour ~90 unites.
 *
 * Corrections par rapport aux sources d'origine (docs/RECONCILIATION.md
 * §3.2-3.3) : "J" dimensionnellement correct, "°" fonctionne (alias
 * deg), "in"/"t" reactivees, "dr" corrige (27+11/32, pas 27*11/32),
 * "st"/"pdl"/"lbf"/"BTU" repris (presents cote Matlab, absents en VBA).
 * ------------------------------------------------------------------ */
static double base_units(const char *name) {
    #define EQ(s) (strcmp(name, s) == 0)

    if (EQ("1") || EQ("#")) return 1.0;
    if (EQ("%")) return 0.01;
    if (EQ("\xE2\x80\xB0")) return 0.001; /* '‰' UTF-8 */

    /* Longueur [L] */
    if (EQ("m")) return METRE;
    if (EQ("\xC3\x85")) return 1e-10 * si_unit("m");           /* 'Å' UTF-8 */
    if (EQ("UA")) return 149597870700.0 * si_unit("m");
    if (EQ("pc")) return 648000.0 / SI_PI * si_unit("UA");
    if (EQ("al")) return SI_C * si_unit("yr") * si_unit("m");
    if (EQ("NM")) return 1852.0 * si_unit("m");

    /* Surface [L^2] */
    if (EQ("b")) return 1e-28 * si_unit("m2");

    /* Volume [L^3] */
    if (EQ("L") || EQ("l")) return si_unit("m3") / 1000.0;

    /* Angle */
    if (EQ("rad")) return RADIAN;
    if (EQ("sr")) return STERADIAN;
    if (EQ("deg") || EQ("\xC2\xB0")) return (SI_PI / 180.0) * si_unit("rad"); /* '°' alias deg */

    /* Temps [T] */
    if (EQ("s")) return SECOND;
    if (EQ("yr")) return 31556926.0 * si_unit("s");
    if (EQ("mn") || EQ("min")) return 60.0 * si_unit("s");
    if (EQ("h")) return 3600.0 * si_unit("s");
    if (EQ("j")) return 24.0 * si_unit("h");
    if (EQ("a")) return 1.0 * si_unit("yr");
    if (EQ("mt")) return 1.0 / 12.0 * si_unit("yr");

    /* Vitesse */
    if (EQ("c")) return SI_C * si_unit("m/s");

    /* Frequence [T^-1] */
    if (EQ("Hz") || EQ("cps")) return si_unit("1/s");
    if (EQ("cpm")) return si_unit("1/min");

    /* Energie [E] */
    if (EQ("J")) return si_unit("kg.m2/s2");
    if (EQ("cal")) return 4.184 * si_unit("J");
    if (EQ("eV")) return SI_E * si_unit("J");
    if (EQ("E_h")) return 4.35974434e-18 * si_unit("J");

    /* Charge electrique [Q] */
    if (EQ("e")) return SI_E;
    if (EQ("C")) return si_unit("A.s");

    /* Courant electrique */
    if (EQ("A")) return AMPERE;

    /* Potentiel electrique */
    if (EQ("V")) return si_unit("J/C");

    /* Resistance */
    if (EQ("O")) return si_unit("ohm");
    if (EQ("ohm")) return si_unit("V/A");

    /* Conductance / capacitance */
    if (EQ("S")) return si_unit("A/V");
    if (EQ("F")) return si_unit("C/V");

    /* Magnetisme */
    if (EQ("Wb")) return si_unit("V.s");
    if (EQ("T")) return si_unit("V.s/m2");
    if (EQ("G")) return 100.0 * si_unit("T") * 1e-6;

    /* Masse [E][T^2][L^-2] */
    if (EQ("g")) return KILOGRAM * 0.001;
    if (EQ("t")) return si_unit("g") * 1e6;

    /* Puissance */
    if (EQ("W")) return si_unit("J/s");

    /* Force */
    if (EQ("N")) return si_unit("J/m");
    if (EQ("dyn")) return 0.0001 * si_unit("N");

    /* Pression */
    if (EQ("Pa")) return si_unit("N/m2");
    if (EQ("bar")) return si_unit("Pa") * 100000.0;
    if (EQ("atm")) return si_unit("Pa") * 101325.0;
    if (EQ("Torr")) return si_unit("Pa") * 133.322368;
    if (EQ("mmHg")) return si_unit("Torr");
    if (EQ("mmH2O")) return 0.00009678409677 * si_unit("atm");
    if (EQ("psi")) return 6894.76 * si_unit("Pa");

    /* Inductance */
    if (EQ("H")) return si_unit("Wb/A");

    /* Temperature (echelle absolue seulement, voir README) */
    if (EQ("K")) return KELVIN;

    /* Quantite de matiere */
    if (EQ("mol")) return MOLE;

    /* Activite */
    if (EQ("Bq")) return 1.0 / si_unit("s");
    if (EQ("Ci")) return 3.7e10 * si_unit("Bq");

    /* Dose absorbee */
    if (EQ("Gy")) return si_unit("J/kg");
    if (EQ("Sv")) return si_unit("Gy");
    if (EQ("rem")) return 1.0 / 100.0 * si_unit("Sv");

    /* Photometrie */
    if (EQ("cd")) return CANDELA;
    if (EQ("lm")) return si_unit("cd.sr");
    if (EQ("lx")) return si_unit("lm/m2");

    /* Divers */
    if (EQ("ppm")) return 1e-6;

    /* Systeme imperial (UK) */
    if (EQ("cfm")) return 28.3168 * si_unit("l/min");
    if (EQ("in")) return 0.0254 * si_unit("m");
    if (EQ("ft")) return 12.0 * si_unit("in");
    if (EQ("yd")) return 3.0 * si_unit("ft");
    if (EQ("fur")) return 220.0 * si_unit("yd");
    if (EQ("mi")) return 1760.0 * si_unit("yd");
    if (EQ("cu in")) return si_unit("in3");
    if (EQ("cu ft")) return si_unit("ft3");
    if (EQ("cu yd")) return si_unit("yd3");
    if (EQ("fl oz")) return 28.413 * si_unit("ml");
    if (EQ("pt")) return 20.0 * si_unit("fl oz");
    if (EQ("qt")) return 2.0 * si_unit("pt");
    if (EQ("gal")) return 8.0 * si_unit("pt");
    if (EQ("gr")) return 64.8 * si_unit("mg");
    if (EQ("dr")) return (27.0 + 11.0 / 32.0) * si_unit("gr");
    if (EQ("oz")) return 28.349523125 * si_unit("g");
    if (EQ("lb")) return 16.0 * si_unit("oz");
    if (EQ("st")) return 14.0 * si_unit("lb");
    if (EQ("pdl")) return 0.1383 * si_unit("N");
    if (EQ("lbf")) return 4.448 * si_unit("N");
    if (EQ("hp")) return 745.7 * si_unit("W");
    if (EQ("BTU")) return 1055.0 * si_unit("J");

    #undef EQ
    return 0.0;
}

static double prefix(const char *name) {
    static const char letters[] = "YZEPTGMkhdcmnpfazy";
    static const double mults[]  = {1e24,1e21,1e18,1e15,1e12,1e9,1e6,1e3,1e2,
                                     1e-1,1e-2,1e-3,1e-9,1e-12,1e-15,1e-18,1e-21,1e-24};
    /* NB: 'm' (milli, 1e-3) et micro (µ, U+00B5, multi-octet) sont geres a
     * part car ambigus en ASCII simple / hors de la table ci-dessus. */

    double direct = base_units(name);
    if (direct > 0.0) return direct;

    size_t len = strlen(name);
    if (len > 1) {
        double rest = base_units(name + 1);
        if (rest > 0.0) {
            char c = name[0];
            for (size_t i = 0; i < sizeof(letters) - 1; i++) {
                if (letters[i] == c) return mults[i] * rest;
            }
            if (c == 'u') return 1e-6 * rest; /* micro, forme ASCII */
            return 0.0;
        }
        /* micro 'µ' = U+00B5 = 0xC2 0xB5 en UTF-8, 2 octets */
        if (len > 2 && (unsigned char)name[0] == 0xC2 && (unsigned char)name[1] == 0xB5) {
            double rest2 = base_units(name + 2);
            if (rest2 > 0.0) return 1e-6 * rest2;
        }
    }
    if (len > 2 && name[0] == 'd' && name[1] == 'a') {
        double rest = base_units(name + 2);
        if (rest > 0.0) return 10.0 * rest;
    }
    return 0.0;
}

double si_prefix_factor(const char *unit_name) { return prefix(unit_name); }

/* --------------------------------------------------------------------
 * Cache memoise (tableau lineaire a taille fixe ; largement suffisant
 * pour le nombre d'unites distinctes utilisees dans un meme programme).
 * ------------------------------------------------------------------ */
#define SI_UNIT_CACHE_MAX 256
static char   cache_keys[SI_UNIT_CACHE_MAX][64];
static double cache_vals[SI_UNIT_CACHE_MAX];
static int    cache_len = 0;

void si_unit_clear_cache(void) { cache_len = 0; }

static int cache_find(const char *key) {
    for (int i = 0; i < cache_len; i++) {
        if (strcmp(cache_keys[i], key) == 0) return i;
    }
    return -1;
}

static void cache_put(const char *key, double val) {
    if (cache_len >= SI_UNIT_CACHE_MAX) return; /* cache plein : pas bloquant, juste plus lent */
    strncpy(cache_keys[cache_len], key, 63);
    cache_keys[cache_len][63] = '\0';
    cache_vals[cache_len] = val;
    cache_len++;
}

/* --------------------------------------------------------------------
 * si_unit : decoupe sur '.', '*', '/', gere les suffixes de puissance
 * 2..6, multiplie/divise, memoise.
 * ------------------------------------------------------------------ */
double si_unit(const char *unit_string) {
    int hit = cache_find(unit_string);
    if (hit >= 0) return cache_vals[hit];

    char buf[128];
    strncpy(buf, unit_string, sizeof(buf) - 1);
    buf[sizeof(buf) - 1] = '\0';

    /* Decoupe `buf` en tokens sur '.', '*', '/' (noms des unites), et
     * capture separement, dans l'ordre, les caracteres separateurs
     * eux-memes (operateurs) : deux tableaux paralleles, plus simple et
     * plus sur qu'une seule passe qui essaierait de faire les deux. */
    char *names[16];
    char  operators[16];
    int   n = 0, oi = 0;

    char *p = buf;
    char *start = buf;
    while (*p) {
        if (*p == '.' || *p == '*' || *p == '/') {
            operators[oi++] = *p;
            *p = '\0';
            names[n++] = start;
            start = p + 1;
        }
        p++;
    }
    names[n] = start;

    double value = 0.0;
    for (int i = 0; i <= n; i++) {
        char *tok = names[i];
        size_t tlen = strlen(tok);
        double v;
        if (tlen >= 2 && tok[tlen - 1] >= '2' && tok[tlen - 1] <= '6' && !isdigit((unsigned char)tok[tlen - 2])) {
            int power = tok[tlen - 1] - '0';
            tok[tlen - 1] = '\0';
            v = pow(prefix(tok), power);
        } else {
            v = prefix(tok);
        }
        if (i == 0) {
            value = v;
        } else {
            char op = operators[i - 1];
            value = (op == '/') ? value / v : value * v;
        }
    }

    if (value <= 0.0) {
        snprintf(si_unit_error, sizeof(si_unit_error),
                 "Unit in [%s] not known. Correct or add unit to si_units.c.", unit_string);
        return NAN;
    }

    si_unit_error[0] = '\0';
    cache_put(unit_string, value);
    return value;
}

double si_siread(const char *text, const char *new_unit) {
    char buf[128];
    strncpy(buf, text, sizeof(buf) - 1);
    buf[sizeof(buf) - 1] = '\0';

    /* dernier token = unite ; premier token = nombre (avec ',' toleree) */
    char *last_space = strrchr(buf, ' ');
    char unit_tok[64];
    double num;
    if (last_space) {
        strncpy(unit_tok, last_space + 1, sizeof(unit_tok) - 1);
        unit_tok[sizeof(unit_tok) - 1] = '\0';
        *last_space = '\0';
        for (char *c = buf; *c; c++) if (*c == ',') *c = '.';
        num = atof(buf);
    } else {
        return NAN;
    }
    return num * si_unit(unit_tok) / si_unit(new_unit);
}
