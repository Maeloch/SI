#include "si_value.h"
#include <math.h>
#include <stdio.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846 /* pas garanti par le C99 strict selon la libc */
#endif

si_value siv_add(si_value a, si_value b) { return si_v(a.n + b.n, hypot(a.u, b.u)); }
si_value siv_sub(si_value a, si_value b) { return si_v(a.n - b.n, hypot(a.u, b.u)); }

si_value siv_mul(si_value a, si_value b) {
    return si_v(a.n * b.n, hypot(a.n * b.u, b.n * a.u));
}

si_value siv_div(si_value a, si_value b) {
    return si_v(a.n / b.n, hypot(a.u / b.n, a.n * b.u / (b.n * b.n)));
}

si_value siv_neg(si_value a) { return si_v(-a.n, a.u); }
si_value siv_abs(si_value a) { return si_v(fabs(a.n), a.u); }

si_value siv_pow(si_value a, double p) {
    return si_v(pow(a.n, p), fabs(a.u * p * pow(a.n, p - 1.0)));
}

si_value siv_mul_s(si_value a, double s) { return siv_mul(a, si_vn(s)); }
si_value siv_div_s(si_value a, double s) { return siv_div(a, si_vn(s)); }
si_value siv_add_s(si_value a, double s) { return siv_add(a, si_vn(s)); }
si_value siv_sub_s(si_value a, double s) { return siv_sub(a, si_vn(s)); }

int siv_lt(si_value a, si_value b) { return a.n < b.n; }
int siv_le(si_value a, si_value b) { return a.n <= b.n; }
int siv_gt(si_value a, si_value b) { return a.n > b.n; }
int siv_ge(si_value a, si_value b) { return a.n >= b.n; }
int siv_eq(si_value a, si_value b) { return a.n == b.n; }

double siv_urel(si_value a) { return a.n != 0.0 ? fabs(a.u / a.n) : INFINITY; }

si_value siv_exp(si_value a) { double e = exp(a.n); return si_v(e, fabs(e * a.u)); }
si_value siv_log(si_value a) { return si_v(log(a.n), fabs(a.u / a.n)); }
si_value siv_log10(si_value a) { return si_v(log10(a.n), fabs(a.u / (a.n * log(10.0)))); }

si_value siv_sqrt(si_value a) { double r = sqrt(a.n); return si_v(r, fabs(a.u / (2.0 * r))); }
si_value siv_cbrt(si_value a) { return siv_pow(a, 1.0 / 3.0); }

si_value siv_sin(si_value a) { return si_v(sin(a.n), fabs(a.u * cos(a.n))); }
si_value siv_cos(si_value a) { return si_v(cos(a.n), fabs(a.u * sin(a.n))); }
si_value siv_tan(si_value a) { double c = cos(a.n); return si_v(tan(a.n), fabs(a.u / (c * c))); }

si_value siv_asin(si_value a) { return si_v(asin(a.n), fabs(a.u / sqrt(1.0 - a.n * a.n))); }
si_value siv_acos(si_value a) { return si_v(acos(a.n), fabs(a.u / sqrt(1.0 - a.n * a.n))); }
si_value siv_atan(si_value a) { return si_v(atan(a.n), fabs(a.u / (1.0 + a.n * a.n))); }

si_value siv_atan2(si_value y, si_value x) {
    double d = x.n * x.n + y.n * y.n;
    return si_v(atan2(y.n, x.n), hypot(x.n / d * y.u, y.n / d * x.u));
}

si_value siv_sinh(si_value a) { return si_v(sinh(a.n), fabs(a.u * cosh(a.n))); }
si_value siv_cosh(si_value a) { return si_v(cosh(a.n), fabs(a.u * sinh(a.n))); }
si_value siv_tanh(si_value a) { double c = cosh(a.n); return si_v(tanh(a.n), fabs(a.u / (c * c))); }

si_value siv_asinh(si_value a) { return si_v(asinh(a.n), fabs(a.u / sqrt(a.n * a.n + 1.0))); }
si_value siv_acosh(si_value a) { return si_v(acosh(a.n), fabs(a.u / sqrt(a.n * a.n - 1.0))); }
si_value siv_atanh(si_value a) { return si_v(atanh(a.n), fabs(a.u / (1.0 - a.n * a.n))); }

si_value siv_erf(si_value a) {
    return si_v(erf(a.n), fabs(a.u * 2.0 / sqrt(M_PI) * exp(-a.n * a.n)));
}
si_value siv_erfc(si_value a) {
    return si_v(erfc(a.n), fabs(a.u * 2.0 / sqrt(M_PI) * exp(-a.n * a.n)));
}

si_value siv_sum(const si_value *values, int n) {
    si_value r = si_v(0.0, 0.0);
    for (int i = 0; i < n; i++) r = siv_add(r, values[i]);
    return r;
}

si_value siv_mean(const si_value *values, int n) {
    return siv_div_s(siv_sum(values, n), (double)n);
}

si_value siv_max(const si_value *values, int n) {
    si_value r = values[0];
    for (int i = 1; i < n; i++) if (values[i].n > r.n) r = values[i];
    return r;
}

si_value siv_min(const si_value *values, int n) {
    si_value r = values[0];
    for (int i = 1; i < n; i++) if (values[i].n < r.n) r = values[i];
    return r;
}

int siv_snprint(char *buf, int bufsize, si_value a) {
    return snprintf(buf, (size_t)bufsize, "%g \xC2\xB1 %g", a.n, a.u); /* ± en UTF-8 */
}
