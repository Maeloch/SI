#include "si_constants.h"
#include "si_units.h"
#include <string.h>
#include <stdio.h>
#include <math.h>

char si_constant_error[128] = "";

/* Alias local pour rapprocher la lecture du .m d'origine */
static si_value c(const char *s);

static si_value V(double n, double u) { return si_v(n, u); }
static si_value U(const char *unit_name, si_value v) { return siv_mul_s(v, si_unit(unit_name)); }

si_value si_constant(const char *symbol) {
    #define EQ(s) (strcmp(symbol, s) == 0)

    if (EQ("pi"))      return U("1", V(3.14159265358979323846, 0));
    if (EQ("c"))       return U("m/s", V(2.99792458e8, 0));
    if (EQ("h"))       return U("eV/s", V(4.135667516e-15, 0.000000091e-15));
    if (EQ("hbar"))    return siv_div_s(c("h"), 2.0 * c("pi").n);
    if (EQ("G"))       return U("m3/kg/s2", V(6.67384e-11, 0.00080e-11));

    if (EQ("P_L"))     return siv_sqrt(siv_div(siv_mul(c("hbar"), c("G")), siv_pow(c("c"), 3)));
    if (EQ("P_M"))     return siv_sqrt(siv_div(siv_mul(c("hbar"), c("c")), c("G")));
    if (EQ("P_T"))     return siv_sqrt(siv_div(siv_mul(c("hbar"), c("G")), siv_pow(c("c"), 5)));
    if (EQ("P_Q"))     return siv_sqrt(siv_mul_s(siv_mul(siv_mul(c("epsilon0"), c("hbar")), c("c")), 4.0 * c("pi").n));
    if (EQ("P_K"))     return siv_sqrt(siv_div(siv_mul(c("hbar"), siv_pow(c("c"), 5)), siv_mul(c("G"), siv_pow(c("kB"), 2))));

    if (EQ("mu0"))     return siv_mul_s(U("V.s/A2/s2", V(1, 0)), 4.0 * c("pi").n * 1e-7);
    if (EQ("epsilon0"))return siv_div(V(1, 0), siv_mul(siv_pow(c("c"), 2), c("mu0")));
    if (EQ("Z0"))      return siv_mul(c("c"), c("mu0"));
    if (EQ("ke"))      return siv_div(V(1, 0), siv_mul_s(c("epsilon0"), 4.0 * c("pi").n));
    if (EQ("e"))       return U("C", V(1.602176565e-19, 0.000000035e-19));
    if (EQ("muB"))     return siv_div_s(siv_mul(c("e"), c("hbar")), 2.0 * c("me").n);
    if (EQ("G0"))      return siv_div(siv_mul_s(siv_pow(c("e"), 2), 2.0), c("h"));
    if (EQ("KJ"))      return siv_div(siv_mul_s(c("e"), 2.0), c("h"));
    if (EQ("phi0"))    return siv_div(V(1, 0), c("KJ"));
    if (EQ("muN"))     return siv_div_s(siv_mul(c("KJ"), siv_pow(c("h"), 2)), 8.0 * c("pi").n * c("mp").n);
    if (EQ("R_K"))     return siv_div(c("h"), siv_pow(c("e"), 2));

    if (EQ("a0"))      return siv_div_s(c("alpha"), 4.0 * c("pi").n * c("Ry").n);
    if (EQ("re"))      return siv_div(siv_pow(c("e"), 2), siv_mul_s(siv_mul(siv_mul(c("epsilon0"), c("me")), siv_pow(c("c"), 2)), 4.0 * c("pi").n));
    if (EQ("me"))      return U("kg", V(9.10938291e-31, 0.00000040e-31));
    if (EQ("GF")) {
        si_value hc3 = siv_pow(siv_mul(c("hbar"), c("c")), 3);
        return siv_mul(siv_mul_s(U("1/GeV2", V(1, 0)), 1.166364e-5), hc3);
    }
    if (EQ("alpha"))   return siv_div(siv_pow(c("e"), 2), siv_mul_s(siv_mul(c("epsilon0"), c("hbar")), 4.0 * c("pi").n * c("c").n));
    if (EQ("E_h"))     return siv_mul(siv_mul_s(c("Ry"), 2.0), siv_mul(c("h"), c("c")));
    if (EQ("mp"))      return U("kg", V(1.672621777e-27, 0.000000074e-27));
    if (EQ("qc"))      return siv_div_s(c("h"), 2.0 * c("me").n);
    if (EQ("Ry"))      return siv_div_s(siv_mul(siv_pow(c("alpha"), 2), siv_mul(c("me"), c("c"))), 2.0 * c("h").n);
    if (EQ("Tc"))      return siv_mul_s(siv_pow(c("re"), 2), 8.0 * c("pi").n / 3.0);

    if (EQ("amu"))     return U("MeV", V(931.494061, 0.000021));
    if (EQ("amc"))     return U("kg", V(1.660538921e-27, 0.000000073e-27));
    if (EQ("NA"))      return U("1/mol", V(6.02214129e23, 0.00000027e23));
    if (EQ("kB"))      return siv_div(c("R"), c("NA"));
    if (EQ("F"))       return siv_mul(c("NA"), c("e"));
    if (EQ("R"))       return U("J/K/mol", V(8.3144621, 0.0000075));
    if (EQ("sigma")) {
        si_value num = siv_mul_s(siv_pow(c("kB"), 4), c("pi").n * c("pi").n);
        si_value den = siv_mul_s(siv_mul(siv_pow(c("hbar"), 3), siv_pow(c("c"), 2)), 60.0);
        return siv_div(num, den);
    }
    if (EQ("b"))       return U("m.K", V(2.8977721e-3, 0.0000026e-3));

    if (EQ("g"))       return U("m/s2", V(9.80665, 0));
    if (EQ("atm"))     return U("Pa", V(101325, 0));
    if (EQ("Mu"))      return U("kg/mol", V(1, 0));

    #undef EQ
    snprintf(si_constant_error, sizeof(si_constant_error),
             "Symbol [%s] not known. Correct or add it to si_constants.c.", symbol);
    return si_v(NAN, NAN);
}

static si_value c(const char *s) { return si_constant(s); }
