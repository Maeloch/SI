#include "si_temperature.h"
#include <stdio.h>

double si_CtoK(double celsius) {
    double k = celsius + 273.15;
    if (k < 0) fprintf(stderr, "si_CtoK: Absolute temperature cannot be negative!\n");
    return k;
}

double si_CtoF(double celsius) { return 9.0 / 5.0 * celsius + 32.0; }

double si_FtoC(double fahrenheit) { return (fahrenheit - 32.0) * 5.0 / 9.0; }

double si_FtoK(double fahrenheit) { return si_CtoK(si_FtoC(fahrenheit)); }

double si_KtoC(double kelvin) {
    if (kelvin < 0) fprintf(stderr, "si_KtoC: Absolute temperature cannot be negative!\n");
    return kelvin - 273.15;
}

double si_KtoF(double kelvin) { return si_CtoF(si_KtoC(kelvin)); }
