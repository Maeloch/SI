function test_si()
% Tests du dossier matlab/, recoupes contre les memes valeurs de reference
% (SI_aide.xlsx) que les tests Python et C — voir docs/RECONCILIATION.md §4.
    addpath(fileparts(mfilename('fullpath')));
    addpath(fullfile(fileparts(mfilename('fullpath')), '..'));

    global n_total n_failed
    n_total = 0; n_failed = 0;

    test_significande();
    test_res_round_reference();
    test_res_round_worked_example();
    test_unit_fixes();
    test_value_arithmetic();
    test_phyc_constants();
    test_temperature();

    printf("\n%d/%d tests passed\n", n_total - n_failed, n_total);
    if n_failed > 0
        error("%d test(s) failed", n_failed);
    end
end

function check(cond, msg)
    global n_total n_failed
    n_total = n_total + 1;
    if ~cond
        n_failed = n_failed + 1;
        printf("FAIL %s\n", msg);
    end
end

function close_ = isclose(a, b, tol)
    if nargin < 3, tol = 1e-9; end
    close_ = abs(a - b) <= tol * max(1, abs(b));
end

function test_significande()
    r = significande(12000);
    check(isclose(r(1),1.2) && r(3)==4, 'significande(12000)');
    r = significande(12000, 0, true);
    check(isclose(r(1),12) && r(3)==3, 'significande(12000,true)');
    r = significande(12000, 100);
    check(isclose(r(1),1.2) && isclose(r(2),0.01) && r(3)==4, 'significande(12000,100)');
    r = significande(12000, 100, true);
    check(isclose(r(1),12) && isclose(r(2),0.1) && r(3)==3, 'significande(12000,100,true)');
end

function test_res_round_reference()
    check(strcmp(res_round(12000,100,1), '12000 (10)'), ['facon1: ' res_round(12000,100,1)]);
    check(strcmp(res_round(12000,100,2), '12000 ± 100'), ['facon2: ' res_round(12000,100,2)]);
    check(strcmp(res_round(12000,100,1,2), '12000 (20)'), ['facon1 k2: ' res_round(12000,100,1,2)]);
    check(strcmp(res_round(12000,100,2,2,true), '12000 ± 200 (k=2)'), ['facon2 k2: ' res_round(12000,100,2,2,true)]);
end

function test_res_round_worked_example()
    % F6 de SI_aide.xlsx : 12000 g/cm3 +/- 100, k=2 -> "12.00 +/- 0.20 kg/cm3"
    % (les .m d'origine n'ont pas de conversion a la francaise integree
    % dans res_round.m lui-meme -- toFrench est specifique au module VBA)
    sig = significande(12000, 100, true);
    body = res_round(sig(1), sig(2), 2, 2, false);
    result = sprintf('%s %sg/cm3', body, prefixe(sig(3)));
    check(strcmp(result, '12.00 ± 0.20 kg/cm3'), ['worked example: ' result]);
end

function test_unit_fixes()
    check(isclose(80*unit('l/min')/unit('m3/h'), 4.8), '80 l/min -> m3/h');
    check(isclose(unit('°'), unit('deg')), '"°" == deg (bug VBA corrige)');
    check(isclose(unit('in'), 0.0254), "'in' reactivee");
    check(isclose(unit('ft'), 12*0.0254), 'chaine imperiale via in');
    check(isclose(unit('t'), 1000), "'t' (tonne)");
    check(isclose(unit('oz')/unit('g'), 28.349523125, 1e-3), "'oz' correcte (chaine dr->oz Matlab, cf. RECONCILIATION.md)");
    check(isclose(unit('lb')/unit('g'), 453.59237, 1e-4), "'lb' correcte");
    check(isclose(unit('dr')/unit('gr'), 27.34375), "'dr' corrige");
    check(isclose(unit('J'), unit('kg.m2/s2')), "'J' dimensionnellement correct");
end

function test_value_arithmetic()
    a = value(3.0, 0.1);
    b = value(2.0, 0.05);
    p = a * b;
    check(p.n == 6.0, '3*2==6');
    check(isclose(p.u, sqrt((3*0.05)^2+(2*0.1)^2)), 'propagation incertitude mul');

    s = a + b;
    check(s.n == 5.0 && isclose(s.u, sqrt(0.1^2+0.05^2)), '3+2==5 propagation add');

    r = sqrt(value(4.0, 0.2));
    check(r.n == 2.0 && isclose(r.u, 0.2/4), 'sqrt(4pm0.2)');
end

function test_phyc_constants()
    [v, u] = cons('pi');
    check(isclose(v, 3.14159265358979, 1e-13), 'cons(pi)');
    [v, u] = cons('g');
    check(v == 9.80665, 'cons(g)');
    [v, u] = cons('me');
    check(isclose(v, 9.10938291e-31, 1e-6) && u > 0, 'cons(me) avec incertitude');
end

function test_temperature()
    check(isclose(CtoF(0), 32, 1e-9), 'CtoF(0)==32 (via Kelvin, artefact flottant ~1e-13 sans consequence)');
    check(isclose(CtoF(100), 212, 1e-9), 'CtoF(100)==212');
    check(isclose(CtoK(0), 273.15), 'CtoK(0)');
    check(isclose(KtoC(CtoK(20)), 20), 'roundtrip C->K->C');
    check(isclose(FtoC(CtoF(37)), 37), 'roundtrip C->F->C');
    check(isclose(KtoF(CtoK(20)), CtoF(20), 1e-6), 'KtoF coherent avec CtoF (ajoutee, absente des .m recus)');
end
