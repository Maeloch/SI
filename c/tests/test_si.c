#include "../include/si.h"
#include <stdio.h>
#include <string.h>
#include <math.h>

static int failed = 0;
static int total = 0;

#define CHECK(cond, msg) do { \
    total++; \
    if (!(cond)) { failed++; printf("FAIL %s:%d  %s\n", __FILE__, __LINE__, msg); } \
} while (0)

#define CLOSE(a, b, tol) (fabs((a) - (b)) <= (tol) * (fabs(b) > 1 ? fabs(b) : 1))

static void test_significande(void) {
    double m, u; int e;
    si_significande(12000, 0, 0, &m, &u, &e);
    CHECK(CLOSE(m, 1.2, 1e-9) && e == 4, "significande(12000)");

    si_significande(12000, 0, 1, &m, &u, &e);
    CHECK(CLOSE(m, 12.0, 1e-9) && e == 3, "significande(12000, multiple_de_trois=1)");

    si_significande(12000, 100, 0, &m, &u, &e);
    CHECK(CLOSE(m, 1.2, 1e-9) && CLOSE(u, 0.01, 1e-9) && e == 4, "significande(12000,100)");

    si_significande(12000, 100, 1, &m, &u, &e);
    CHECK(CLOSE(m, 12.0, 1e-9) && CLOSE(u, 0.1, 1e-9) && e == 3, "significande(12000,100,1)");
}

static void test_exposant_prefixe(void) {
    CHECK(si_exposant(12000, 0) == 4, "exposant(12000)");
    CHECK(si_exposant(12000, 1) == 3, "exposant(12000,1)");
    CHECK(strcmp(si_prefixe(4), "") == 0, "prefixe(4) == \"\"");
    CHECK(strcmp(si_prefixe(3), "k") == 0, "prefixe(3) == \"k\"");
}

static void test_res_round_reference(void) {
    char buf[128];
    si_res_round(buf, sizeof buf, 12000, 100, SI_FMT_V_PARENS_U, 1, 0, "", 1);
    CHECK(strcmp(buf, "12 000 (10)") == 0, buf);

    si_res_round(buf, sizeof buf, 12000, 100, SI_FMT_V_PM_U, 1, 0, "", 1);
    CHECK(strcmp(buf, "12 000 \xC2\xB1 100") == 0, buf);

    si_res_round(buf, sizeof buf, 12000, 100, SI_FMT_V_PARENS_U, 2, 0, "", 1);
    CHECK(strcmp(buf, "12 000 (20)") == 0, buf);

    si_res_round(buf, sizeof buf, 12000, 100, SI_FMT_V_PM_U, 2, 1, "", 1);
    CHECK(strcmp(buf, "12 000 \xC2\xB1 200 (k=2)") == 0, buf);
}

static void test_res_round_worked_example(void) {
    double m, u; int e;
    si_significande(12000, 100, 1, &m, &u, &e);
    char body[64];
    si_res_round(body, sizeof body, m, u, SI_FMT_V_PM_U, 2, 0, "", 1);
    char full[96];
    snprintf(full, sizeof full, "%s %sg/cm3", body, si_prefixe(e));
    CHECK(strcmp(full, "12,00 \xC2\xB1 0,20 kg/cm3") == 0, full);
}

static void test_unit_fixes(void) {
    CHECK(CLOSE(80.0 * si_unit("l/min") / si_unit("m3/h"), 4.8, 1e-9), "80 l/min -> m3/h");
    CHECK(CLOSE(si_siread("80 l/min", "m3/h"), 4.8, 1e-9), "siread");
    CHECK(CLOSE(si_unit("\xC2\xB0"), si_unit("deg"), 1e-9), "'°' == deg (bug VBA corrige)");
    CHECK(CLOSE(si_unit("in"), 0.0254, 1e-9), "'in' reactivee");
    CHECK(CLOSE(si_unit("ft"), 12 * 0.0254, 1e-9), "chaine imperiale via 'in'");
    CHECK(CLOSE(si_unit("t"), 1000.0, 1e-9), "'t' (tonne) reactivee");
    CHECK(CLOSE(si_unit("oz") / si_unit("g"), 28.349523125, 1e-6), "'oz' correcte");
    CHECK(CLOSE(si_unit("lb") / si_unit("g"), 453.59237, 1e-4), "'lb' correcte");
    CHECK(CLOSE(si_unit("dr") / si_unit("gr"), 27.34375, 1e-9), "'dr' corrige (27+11/32)");
    CHECK(CLOSE(si_unit("J"), si_unit("kg.m2/s2"), 1e-9), "'J' dimensionnellement correct");
    CHECK(isnan(si_unit("not_a_real_unit")), "unite inconnue -> NAN");
}

static void test_value_arithmetic(void) {
    si_value a = si_v(3.0, 0.1);
    si_value b = si_v(2.0, 0.05);
    si_value p = siv_mul(a, b);
    CHECK(p.n == 6.0, "3*2==6");
    CHECK(CLOSE(p.u, hypot(3.0 * 0.05, 2.0 * 0.1), 1e-12), "propagation incertitude mul");

    si_value s = siv_add(a, b);
    CHECK(s.n == 5.0 && CLOSE(s.u, hypot(0.1, 0.05), 1e-12), "3+2==5, propagation add");

    si_value r = siv_sqrt(si_v(4.0, 0.2));
    CHECK(r.n == 2.0 && CLOSE(r.u, 0.2 / 4.0, 1e-9), "sqrt(4±0.2)");
}

static void test_temperature(void) {
    CHECK(si_CtoF(0) == 32.0, "CtoF(0)==32");
    CHECK(si_CtoF(100) == 212.0, "CtoF(100)==212");
    CHECK(CLOSE(si_CtoK(0), 273.15, 1e-9), "CtoK(0)");
    CHECK(CLOSE(si_KtoC(si_CtoK(20)), 20.0, 1e-9), "roundtrip C->K->C");
    CHECK(CLOSE(si_FtoC(si_CtoF(37)), 37.0, 1e-9), "roundtrip C->F->C");
    CHECK(CLOSE(si_KtoF(si_CtoK(20)), si_CtoF(20), 1e-6), "KtoF coherent avec CtoF");
}

static void test_constants(void) {
    si_value pi = si_constant("pi");
    CHECK(CLOSE(pi.n, 3.14159265358979, 1e-13), "constant(pi)");
    si_value g = si_constant("g");
    CHECK(g.n == 9.80665, "constant(g)");
    si_value me = si_constant("me");
    CHECK(CLOSE(me.n, 9.10938291e-31, 1e-6) && me.u > 0, "constant(me) avec incertitude");
}

int main(void) {
    test_significande();
    test_exposant_prefixe();
    test_res_round_reference();
    test_res_round_worked_example();
    test_unit_fixes();
    test_value_arithmetic();
    test_temperature();
    test_constants();

    printf("\n%d/%d tests passed\n", total - failed, total);
    return failed ? 1 : 0;
}
